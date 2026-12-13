CREATE OR REPLACE PROCEDURE activate_invitation_discounts(
    p_invitation_id BIGINT
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_inviter_account_id BIGINT;
    v_invitee_account_id BIGINT;
    v_invitation_status VARCHAR(20);
    v_discount_count INTEGER;
    v_pending_discount_count INTEGER;
BEGIN
    -- 1. Retrieve the invitation and its participants.
    SELECT
        inviter_account_id,
        invitee_account_id,
        invitation_status
    INTO
        v_inviter_account_id,
        v_invitee_account_id,
        v_invitation_status
    FROM invitations
    WHERE invitation_id = p_invitation_id;

    -- 2. Validate that the invitation exists.
    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Invitation % does not exist.',
            p_invitation_id;
    END IF;

    -- 3. Validate that the invitation was accepted.
    IF v_invitation_status <> 'ACCEPTED'
        OR v_invitee_account_id IS NULL THEN
        RAISE EXCEPTION
            'Invitation % has not been accepted.',
            p_invitation_id;
    END IF;

    -- 4. Check that both discount records exist.
    SELECT COUNT(*)
    INTO v_discount_count
    FROM account_discounts
    WHERE invitation_id = p_invitation_id
      AND account_id IN (
                         v_inviter_account_id,
                         v_invitee_account_id
        );

    IF v_discount_count <> 2 THEN
        RAISE EXCEPTION
            'Invitation % must have exactly two discount records.',
            p_invitation_id;
    END IF;

    -- 5. Check that both discounts are still pending.
    SELECT COUNT(*)
    INTO v_pending_discount_count
    FROM account_discounts
    WHERE invitation_id = p_invitation_id
      AND account_id IN (
                         v_inviter_account_id,
                         v_invitee_account_id
        )
      AND discount_status = 'PENDING';

    IF v_pending_discount_count <> 2 THEN
        RAISE EXCEPTION
            'Both discounts for invitation % must be PENDING.',
            p_invitation_id;
    END IF;

    -- 6. Activate both discounts together.
    UPDATE account_discounts
    SET discount_status = 'ACTIVE'
    WHERE invitation_id = p_invitation_id
      AND account_id IN (
                         v_inviter_account_id,
                         v_invitee_account_id
        );

    RAISE NOTICE
        'Both invitation discounts for invitation % are now ACTIVE.',
        p_invitation_id;

END;
$$;