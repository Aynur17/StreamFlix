# StreamFlix Database Testing

## 1. Purpose

This directory contains tests used to verify the correctness, integrity, and expected behaviour of the StreamFlix database.

Testing is performed during database development to identify problems early and to verify that database constraints and implemented functionality behave as expected.

The tests are designed to cover:

- Valid data insertion
- Invalid data rejection
- Default values
- Primary keys and unique constraints
- Foreign key relationships
- Check constraints
- Database functions and procedures
- Triggers
- Views
- Database permissions and security

Tests use temporary data whenever possible. Transactions and rollback operations are used to prevent test data from unnecessarily modifying the development database.

---

## 2. Test Directory Structure

```text
tests/
├── README.md
├── schema/
│   ├── accounts_test.sql
│   ├── age_categories_test.sql
│   ├── profiles_test.sql
│   ├── titles_test.sql
│   ├── films_test.sql
│   ├── series_test.sql
│   ├── seasons_test.sql
│   ├── episodes_test.sql
│   ├── viewing_guidelines_test.sql
│   ├── genres_test.sql
│   ├── playback_qualities_test.sql
│   ├── title_viewing_guidelines_test.sql
│   ├── title_genres_test.sql
│   ├── title_playback_qualities_test.sql
│   ├── profile_preferences_test.sql
│   ├── profile_genres_test.sql
│   ├── profile_viewing_guidelines_test.sql
│   ├── viewing_histories_test.sql
│   ├── watchlists_test.sql
│   ├── subscription_plans_test.sql
│   ├── account_subscriptions_test.sql
│   ├── payments_test.sql
│   ├── invitations_test.sql
│   ├── account_discounts_test.sql
│   └── verification_tokens_test.sql
├── procedures/
│   └── activate_invitation_discounts_test.sql
├── triggers/
│   ├── remove_completed_titles_from_watchlist_test.sql
│   └── validate_viewing_history_episode_test.sql
├── test_junior_employee_account_view.sql
├── test_mid_level_employee_account_view.sql
├── test_mid_level_employee_profile_preferences_view.sql
├── test_mid_level_employee_profile_genres_view.sql
├── test_mid_level_employee_profile_viewing_guidelines_view.sql
├── test_senior_employee_subscription_view.sql
├── test_senior_employee_payment_view.sql
└── test_senior_employee_viewing_history_view.sql
```

### Directory responsibilities

| Directory | Purpose |
|---|---|
| `schema/` | Tests related to table structures, data types, defaults, constraints, and data integrity. |
| `functions/` | Tests for database functions. |
| `procedures/` | Tests for stored procedures and their business logic. |
| `triggers/` | Tests for automated database behaviour triggered by data changes. |
| `views/` | Tests for database views and the information they expose. |
| `security/` | Tests for roles, privileges, and access restrictions. |

Additional test directories will be created as the database implementation progresses and when they are needed.

---

## 3. Testing conventions

The following conventions are used when creating database tests:

- Tests are grouped by database table or major database component rather than creating a separate file for every individual test case.
- Each test case receives a unique identifier.
- Test cases are separated and documented using SQL comments.
- Both valid and invalid inputs are tested where applicable.
- Conditional checks are used to verify expected results.
- Expected constraint violations are handled explicitly.
- Successful tests report their results using `RAISE NOTICE`.
- Temporary test data is rolled back whenever possible.
- Tests should be reproducible and should not depend on previously created test data.

### Test ID conventions

| Prefix | Component |
|---|---|
| `ACC` | Accounts |
| `AGE` | Age Categories |
| `PRO` | Profiles |
| `TIT` | Titles |
| `FIL` | Films |
| `SER` | Series |
| `SEA` | Seasons |
| `EPI` | Episodes |
| `VG` | Viewing Guidelines |
| `GEN` | Genres |
| `PQ` | Playback Qualities |
| `TVG` | Title Viewing Guidelines |
| `TG` | Title Genres |
| `TPQ` | Title Playback Qualities |
| `PP` | Profile Preferences |
| `PGEN` | Profile Genres |
| `PVG` | Profile Viewing Guidelines |
| `INV` | Invitations |
| `ADIS` | Account Discounts |
| `VT` | Verification Tokens |
| `VH` | Viewing Histories |
| `WL` | Watchlists |
| `SPL` | Subscription Plans |
| `ASUB` | Account Subscriptions |
| `PAY` | Payments |
| `JEV` | Junior Employee Views |
| `MEV` | Mid-level Employee Views |
| `SEV` | Senior Employee Views |
| `TRG-WL` | Watchlist Completion Trigger |
| `VH-INT` | Viewing History Episode-Series Integrity Trigger |
| `PROC-ADIS` | Activate Invitation Discounts Procedure |

Prefixes will be expanded as additional database components are implemented.

---

## 4. Executing SQL tests

Tests are executed against the PostgreSQL database running through Docker Compose.

### Database connection

| Setting | Value |
|---|---|
| DBMS | PostgreSQL 17 |
| Host | `localhost` |
| Port | `5432` |
| Database | `streamflix` |
| Schema | `public` |

### Execution through IntelliJ IDEA

1. Open the relevant SQL test file.
2. Ensure the execution target is connected to `streamflix.public`.
3. Select the test script.
4. Execute it using the SQL editor's execution command.
5. Review the execution output.
6. Verify that the expected success messages are present and that the script completes successfully.

Tests use `RAISE NOTICE` to report successful test execution and conditional checks to verify expected results.

Expected database errors are handled explicitly within individual test blocks. If an unexpected result occurs, the test raises an exception indicating that the test failed.

---

## 5. Test results

The following sections document the tests that have been executed and verified successfully.

### Accounts table

**Test file:** `schema/accounts_test.sql`

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| ACC-01 | Account creation and default values | Account is created and defaults are applied correctly | PASS |
| ACC-02 | Invalid account status | Invalid status rejected | PASS |
| ACC-03 | Negative failed login attempts | Negative value rejected | PASS |
| ACC-04 | Duplicate email | Duplicate email rejected | PASS |
| ACC-05 | NULL email | NULL email rejected | PASS |
| ACC-06 | NULL password hash | NULL password hash rejected | PASS |
| ACC-07 | Valid account statuses | All permitted statuses accepted | PASS |
| ACC-08 | Valid failed login attempts | Valid values accepted | PASS |

**Result:** 8/8 tests passed.

Date executed: 23 November 2026

---

### Age Categories table

**Test file:** `schema/age_categories_test.sql`

The Age Categories table uses the Dutch Kijkwijzer age classification system. The database restricts category names and minimum ages to the supported categories and ensures that each category is paired with its corresponding minimum age.

| Category | Minimum age |
|---|---:|
| AL | 0 |
| 6 | 6 |
| 9 | 9 |
| 12 | 12 |
| 14 | 14 |
| 16 | 16 |
| 18 | 18 |

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| AGE-01 | Valid Kijkwijzer categories | All seven valid categories accepted | PASS |
| AGE-02 | Automatic ID generation | Category ID generated automatically | PASS |
| AGE-03 | Duplicate category names | Duplicate category rejected | PASS |
| AGE-04 | Invalid category name | Invalid category rejected | PASS |
| AGE-05 | Invalid minimum age | Unsupported minimum age rejected | PASS |
| AGE-06 | Category and minimum age mismatch | Incorrect category-age combination rejected | PASS |
| AGE-07 | NULL category name | NULL category name rejected | PASS |
| AGE-08 | NULL minimum age | NULL minimum age rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 23 November 2026

All test data was removed using transaction rollback.

---

### Profiles table

**Test file:** `schema/profiles_test.sql`

The Profiles table stores individual user profiles associated with an account. Each profile is linked to an account and an age category. Profile images are optional.

Profile names must be unique within the same account, regardless of capitalization. However, different accounts are allowed to use the same profile name.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| PRO-01 | Valid profile creation | Profile created successfully | PASS |
| PRO-02 | Automatic profile ID generation | Profile ID generated automatically | PASS |
| PRO-03 | Optional profile image | Profile without image accepted | PASS |
| PRO-04 | Nonexistent account ID | Invalid account reference rejected | PASS |
| PRO-05 | Nonexistent age category ID | Invalid age category reference rejected | PASS |
| PRO-06 | Duplicate profile name within the same account | Duplicate name rejected | PASS |
| PRO-07 | Case-insensitive duplicate profile name | Name differing only by capitalization rejected | PASS |
| PRO-08 | Same profile name for different accounts | Duplicate name allowed for another account | PASS |
| PRO-09 | NULL profile name | NULL profile name rejected | PASS |
| PRO-10 | NULL account ID | NULL account ID rejected | PASS |
| PRO-11 | NULL age category ID | NULL age category ID rejected | PASS |

**Result:** 11/11 tests passed, 0 failures.

Date executed: 23 November 2026

All test data was removed using transaction rollback.

---

### Titles table

**Test file:** `schema/titles_test.sql`

The Titles table acts as the central entity for all content available in StreamFlix. It stores general information shared by films and series, including the title name, description, release date, title type, and age category.

The `title_type` column determines whether a title is classified as a `FILM` or a `SERIES`. Each title must also be associated with an existing age category.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| TIT-01 | Valid film title | Film title inserted successfully | PASS |
| TIT-02 | Valid series title | Series title inserted successfully | PASS |
| TIT-03 | Automatic title ID generation | Title ID generated automatically | PASS |
| TIT-04 | NULL description | Title without description accepted | PASS |
| TIT-05 | NULL release date | Title without release date accepted | PASS |
| TIT-06 | NULL title name | NULL title name rejected | PASS |
| TIT-07 | NULL title type | NULL title type rejected | PASS |
| TIT-08 | Invalid title type | Unsupported title type rejected | PASS |
| TIT-09 | NULL age category | NULL age category rejected | PASS |
| TIT-10 | Nonexistent age category ID | Invalid age category reference rejected | PASS |

**Result:** 10/10 tests passed, 0 failures.

Date executed: 24 November 2026

All test data was removed using transaction rollback.

---

### Films table

**Test file:** `schema/films_test.sql`

The Films table stores film-specific information. Each film is connected to an existing record in the Titles table and stores its duration in seconds.

Film durations must be greater than zero. The `title_id` also acts as the primary key, ensuring that the same title cannot be registered more than once in the Films table.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| FIL-01 | Valid film creation | Film created successfully | PASS |
| FIL-02 | Positive duration | Film with valid duration accepted | PASS |
| FIL-03 | Zero duration | Duration of zero rejected | PASS |
| FIL-04 | Negative duration | Negative duration rejected | PASS |
| FIL-05 | Nonexistent title ID | Invalid title reference rejected | PASS |
| FIL-06 | Duplicate title ID | Duplicate film rejected | PASS |
| FIL-07 | NULL title ID | NULL title ID rejected | PASS |
| FIL-08 | NULL duration | NULL duration rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 24 November 2026

All test data was removed using transaction rollback.

---

### Series table

**Test file:** `schema/series_test.sql`

The Series table stores the series-specific classification of content. Each series is linked to an existing record in the Titles table, with the `title_id` serving as both the primary key and a foreign key.

This ensures that a series record cannot exist without a corresponding title record.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| SER-01 | Valid series creation | Series created successfully | PASS |
| SER-02 | Nonexistent title ID | Invalid title reference rejected | PASS |
| SER-03 | Duplicate title ID | Duplicate series rejected | PASS |
| SER-04 | NULL title ID | NULL title ID rejected | PASS |

**Result:** 4/4 tests passed, 0 failures.

Date executed: 24 November 2026

All test data was removed using transaction rollback.

---

### Seasons table

**Test file:** `schema/seasons_test.sql`

The Seasons table stores the seasons belonging to a series. Each season is linked to an existing series through the `series_id` foreign key.

Season numbers must be greater than zero. A unique constraint on `(series_id, season_number)` ensures that a series cannot contain duplicate season numbers while allowing different series to have seasons with the same number.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| SEA-01 | Valid season creation | Season created successfully | PASS |
| SEA-02 | Automatic season ID generation | Season ID generated automatically | PASS |
| SEA-03 | Season number zero | Season number of zero rejected | PASS |
| SEA-04 | Negative season number | Negative season number rejected | PASS |
| SEA-05 | Nonexistent series ID | Invalid series reference rejected | PASS |
| SEA-06 | Duplicate season number within the same series | Duplicate season rejected | PASS |
| SEA-07 | Same season number in different series | Same season number allowed for another series | PASS |
| SEA-08 | NULL series ID | NULL series ID rejected | PASS |
| SEA-09 | NULL season number | NULL season number rejected | PASS |

**Result:** 9/9 tests passed, 0 failures.

Date executed: 24 November 2026

All test data was removed using transaction rollback.

---

### Episodes table

**Test file:** `schema/episodes_test.sql`

The Episodes table stores individual episodes belonging to a season. Each episode is connected to an existing season through the `season_id` foreign key.

Episodes have a required episode number, name, and duration. Descriptions are optional. Episode numbers and durations must be greater than zero.

The unique constraint on `(season_id, episode_number)` prevents duplicate episode numbers within the same season while allowing episode numbering to restart in a different season.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| EPI-01 | Valid episode creation | Episode created successfully | PASS |
| EPI-02 | Automatic episode ID generation | Episode ID generated automatically | PASS |
| EPI-03 | Optional episode description | Episode without description accepted | PASS |
| EPI-04 | Episode number zero | Episode number of zero rejected | PASS |
| EPI-05 | Negative episode number | Negative episode number rejected | PASS |
| EPI-06 | Nonexistent season ID | Invalid season reference rejected | PASS |
| EPI-07 | Duplicate episode number within the same season | Duplicate episode rejected | PASS |
| EPI-08 | Same episode number in different seasons | Same episode number allowed in another season | PASS |
| EPI-09 | NULL season ID | NULL season ID rejected | PASS |
| EPI-10 | NULL episode number | NULL episode number rejected | PASS |
| EPI-11 | NULL episode name | NULL episode name rejected | PASS |
| EPI-12 | NULL duration | NULL duration rejected | PASS |

**Result:** 12/12 tests passed, 0 failures.

Date executed: 24 November 2026

All test data was removed using transaction rollback.

---

### Viewing Guidelines table

**Test file:** `schema/viewing_guidelines_test.sql`

The Viewing Guidelines table stores content descriptors that can be associated with titles. Guideline names are required, must not contain leading or trailing whitespace, and are unique regardless of capitalization. The description is optional.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| VG-01 | Valid guideline creation | Guideline created successfully | PASS |
| VG-02 | Automatic guideline ID generation | Guideline ID generated automatically | PASS |
| VG-03 | NULL description | Guideline without description accepted | PASS |
| VG-04 | Duplicate guideline name | Duplicate name rejected | PASS |
| VG-05 | Case-insensitive duplicate guideline name | Name differing only by capitalization rejected | PASS |
| VG-06 | Leading whitespace in guideline name | Name with leading whitespace rejected | PASS |
| VG-07 | Trailing whitespace in guideline name | Name with trailing whitespace rejected | PASS |
| VG-08 | NULL guideline name | NULL guideline name rejected | PASS |
| VG-09 | Guideline name exceeding maximum length | Name longer than 100 characters rejected | PASS |

**Result:** 9/9 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Genres table

**Test file:** `schema/genres_test.sql`

The Genres table stores the genres that can be assigned to content titles. Genre names are required, must not contain leading or trailing whitespace, and are unique regardless of capitalization.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| GEN-01 | Valid genre creation | Genre created successfully | PASS |
| GEN-02 | Automatic genre ID generation | Genre ID generated automatically | PASS |
| GEN-03 | Duplicate genre name | Duplicate name rejected | PASS |
| GEN-04 | Case-insensitive duplicate genre name | Name differing only by capitalization rejected | PASS |
| GEN-05 | Leading whitespace in genre name | Name with leading whitespace rejected | PASS |
| GEN-06 | Trailing whitespace in genre name | Name with trailing whitespace rejected | PASS |
| GEN-07 | NULL genre name | NULL genre name rejected | PASS |
| GEN-08 | Genre name exceeding maximum length | Name longer than 100 characters rejected | PASS |
| GEN-09 | Valid multiword genre name | Multiword genre name accepted | PASS |

**Result:** 9/9 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Playback Qualities table

**Test file:** `schema/playback_qualities_test.sql`

The Playback Qualities table stores the playback quality options supported by StreamFlix. Quality names are restricted to `SD`, `HD`, and `UHD`, and each quality name must be unique.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| PQ-01 | Standard Definition quality | `SD` accepted | PASS |
| PQ-02 | High Definition quality | `HD` accepted | PASS |
| PQ-03 | Ultra High Definition quality | `UHD` accepted | PASS |
| PQ-04 | Automatic quality ID generation | Quality ID generated automatically | PASS |
| PQ-05 | Duplicate quality name | Duplicate quality rejected | PASS |
| PQ-06 | Unsupported quality name | Unsupported value rejected | PASS |
| PQ-07 | NULL quality name | NULL quality name rejected | PASS |
| PQ-08 | Quality name exceeding maximum length | Name longer than 10 characters rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Title Viewing Guidelines table

**Test file:** `schema/title_viewing_guidelines_test.sql`

The Title Viewing Guidelines table connects titles with viewing guidelines. This junction table supports a many-to-many relationship: a title can have multiple guidelines, and the same guideline can be assigned to multiple titles.

The composite primary key on `(title_id, guideline_id)` prevents the same guideline from being assigned to the same title more than once. Both columns are required foreign keys.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| TVG-01 | Valid title-guideline association | Association inserted successfully | PASS |
| TVG-02 | Multiple guidelines for one title | Multiple associations accepted | PASS |
| TVG-03 | Same guideline assigned to different titles | Associations accepted | PASS |
| TVG-04 | Duplicate title-guideline association | Duplicate association rejected | PASS |
| TVG-05 | Nonexistent title ID | Invalid title reference rejected | PASS |
| TVG-06 | Nonexistent guideline ID | Invalid guideline reference rejected | PASS |
| TVG-07 | NULL title ID | NULL title ID rejected | PASS |
| TVG-08 | NULL guideline ID | NULL guideline ID rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Title Genres table

**Test file:** `schema/title_genres_test.sql`

The Title Genres table connects titles with genres. This junction table supports a many-to-many relationship: a title can have multiple genres, and the same genre can be assigned to multiple titles.

The composite primary key on `(title_id, genre_id)` prevents duplicate associations. Both columns are required foreign keys.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| TG-01 | Valid title-genre association | Association inserted successfully | PASS |
| TG-02 | Multiple genres for one title | Multiple associations accepted | PASS |
| TG-03 | Same genre assigned to different titles | Associations accepted | PASS |
| TG-04 | Duplicate title-genre association | Duplicate association rejected | PASS |
| TG-05 | Nonexistent title ID | Invalid title reference rejected | PASS |
| TG-06 | Nonexistent genre ID | Invalid genre reference rejected | PASS |
| TG-07 | NULL title ID | NULL title ID rejected | PASS |
| TG-08 | NULL genre ID | NULL genre ID rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Title Playback Qualities table

**Test file:** `schema/title_playback_qualities_test.sql`

The Title Playback Qualities table connects titles with supported playback qualities. This junction table supports a many-to-many relationship: a title can support multiple playback qualities, and the same playback quality can be available for multiple titles.

The composite primary key on `(title_id, quality_id)` prevents duplicate associations. Both columns are required foreign keys.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| TPQ-01 | Valid title-playback quality association | Association inserted successfully | PASS |
| TPQ-02 | Multiple playback qualities for one title | Multiple associations accepted | PASS |
| TPQ-03 | Same playback quality assigned to different titles | Associations accepted | PASS |
| TPQ-04 | Duplicate title-playback quality association | Duplicate association rejected | PASS |
| TPQ-05 | Nonexistent title ID | Invalid title reference rejected | PASS |
| TPQ-06 | Nonexistent quality ID | Invalid quality reference rejected | PASS |
| TPQ-07 | NULL title ID | NULL title ID rejected | PASS |
| TPQ-08 | NULL quality ID | NULL quality ID rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Profile Preferences table

**Test file:** `schema/profile_preferences_test.sql`

The Profile Preferences table stores content preferences associated with an individual profile. Each profile can have one preference record. The preferred content type defaults to `BOTH` and is restricted to `FILM`, `SERIES`, or `BOTH`. The minimum age category is optional and references the Age Categories table.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| PP-01 | Valid preference creation | Preference created successfully | PASS |
| PP-02 | Automatic preference ID generation | Preference ID generated automatically | PASS |
| PP-03 | Default content type and optional minimum age | `BOTH` default applied and minimum age left NULL | PASS |
| PP-04 | SERIES content type | `SERIES` accepted | PASS |
| PP-05 | Explicit BOTH content type | `BOTH` accepted | PASS |
| PP-06 | Duplicate profile preference | Duplicate preference rejected | PASS |
| PP-07 | Invalid preferred content type | Unsupported content type rejected | PASS |
| PP-08 | NULL preferred content type | NULL content type rejected | PASS |
| PP-09 | Nonexistent profile ID | Invalid profile reference rejected | PASS |
| PP-10 | Nonexistent minimum age category ID | Invalid age category reference rejected | PASS |
| PP-11 | NULL profile ID | NULL profile ID rejected | PASS |
| PP-12 | Explicit NULL minimum age category | NULL minimum age category accepted | PASS |

**Result:** 12/12 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Profile Genres table

**Test file:** `schema/profile_genres_test.sql`

The Profile Genres table connects profiles with their preferred genres. This junction table supports a many-to-many relationship: a profile can have multiple preferred genres, and the same genre can be preferred by multiple profiles.

The composite primary key on `(profile_id, genre_id)` prevents duplicate genre preferences for the same profile. Both columns are required foreign keys.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| PGEN-01 | Valid profile-genre association | Association inserted successfully | PASS |
| PGEN-02 | Multiple genres for one profile | Multiple associations accepted | PASS |
| PGEN-03 | Same genre assigned to different profiles | Associations accepted | PASS |
| PGEN-04 | Duplicate profile-genre association | Duplicate association rejected | PASS |
| PGEN-05 | Nonexistent profile ID | Invalid profile reference rejected | PASS |
| PGEN-06 | Nonexistent genre ID | Invalid genre reference rejected | PASS |
| PGEN-07 | NULL profile ID | NULL profile ID rejected | PASS |
| PGEN-08 | NULL genre ID | NULL genre ID rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Profile Viewing Guidelines table

**Test file:** `schema/profile_viewing_guidelines_test.sql`

The Profile Viewing Guidelines table connects profiles with viewing guidelines they want to exclude or allow in their catalogue results. The `is_excluded` column defaults to `TRUE`, meaning a guideline is excluded unless the profile explicitly sets it to `FALSE`.

The composite primary key on `(profile_id, guideline_id)` prevents duplicate configuration of the same guideline for a profile. Both columns are required foreign keys.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| PVG-01 | Valid profile-guideline association | Association inserted successfully | PASS |
| PVG-02 | Default exclusion setting | `is_excluded` defaults to TRUE | PASS |
| PVG-03 | Explicitly include a viewing guideline | FALSE exclusion setting accepted | PASS |
| PVG-04 | Same guideline assigned to different profiles | Associations accepted | PASS |
| PVG-05 | Duplicate profile-guideline association | Duplicate association rejected | PASS |
| PVG-06 | Nonexistent profile ID | Invalid profile reference rejected | PASS |
| PVG-07 | Nonexistent guideline ID | Invalid guideline reference rejected | PASS |
| PVG-08 | NULL profile ID | NULL profile ID rejected | PASS |
| PVG-09 | NULL guideline ID | NULL guideline ID rejected | PASS |
| PVG-10 | NULL exclusion setting | NULL `is_excluded` rejected | PASS |

**Result:** 10/10 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Viewing Histories table

**Test file:** `schema/viewing_histories_test.sql`

The Viewing Histories table records the content watched by a profile, including the associated title, optional episode, viewing start time, duration watched, completion status, and playback position. It also records whether playback automatically continued.

The `episode_id` column is optional because a viewing record may refer to a film without a specific episode. The current foreign keys verify that the referenced title and episode exist, but do not verify that the episode belongs to the series identified by `title_id`. This cross-table consistency rule remains a separate design consideration.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| VH-01 | Valid viewing history record | Record inserted successfully | PASS |
| VH-02 | Automatic viewing ID generation | Viewing ID generated automatically | PASS |
| VH-03 | Default values | Default timestamp, playback position, completion status, and auto-continue setting applied | PASS |
| VH-04 | NULL episode ID | NULL episode ID accepted | PASS |
| VH-05 | Valid episode reference | Existing episode reference accepted | PASS |
| VH-06 | Invalid profile ID | Invalid profile reference rejected | PASS |
| VH-07 | Invalid title ID | Invalid title reference rejected | PASS |
| VH-08 | Invalid episode ID | Invalid episode reference rejected | PASS |
| VH-09 | NULL profile ID | NULL profile ID rejected | PASS |
| VH-10 | NULL title ID | NULL title ID rejected | PASS |
| VH-11 | NULL start timestamp | NULL `started_at` rejected | PASS |
| VH-12 | NULL watched duration | NULL `duration_watched` rejected | PASS |
| VH-13 | Negative watched duration | Negative `duration_watched` rejected | PASS |
| VH-14 | NULL playback position | NULL `last_position` rejected | PASS |
| VH-15 | Negative playback position | Negative `last_position` rejected | PASS |
| VH-16 | NULL completion status | NULL `is_completed` rejected | PASS |
| VH-17 | NULL auto-continue setting | NULL `auto_continued` rejected | PASS |

**Result:** 17/17 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Watchlists table

**Test file:** `schema/watchlists_test.sql`

The Watchlists table connects profiles with titles they want to save for later. Each entry records the profile, the selected title, and the date and time the title was added.

The composite unique constraint on `(profile_id, title_id)` prevents the same title from being added more than once to the same profile's watchlist. The same title can still appear in the watchlists of different profiles.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| WL-01 | Valid watchlist entry | Entry inserted successfully | PASS |
| WL-02 | Automatic watchlist ID generation | Watchlist ID generated automatically | PASS |
| WL-03 | Default added timestamp | `added_at` timestamp applied automatically | PASS |
| WL-04 | Duplicate title in the same profile's watchlist | Duplicate entry rejected | PASS |
| WL-05 | Same title in a different profile's watchlist | Entry accepted | PASS |
| WL-06 | Invalid profile ID | Invalid profile reference rejected | PASS |
| WL-07 | Invalid title ID | Invalid title reference rejected | PASS |
| WL-08 | NULL profile ID | NULL profile ID rejected | PASS |
| WL-09 | NULL title ID | NULL title ID rejected | PASS |

**Result:** 9/9 tests passed, 0 failures.

Date executed: 2 December 2026

All test data was removed using transaction rollback.

---

### Subscription Plans table

**Test file:** `schema/subscription_plans_test.sql`

The Subscription Plans table stores the available StreamFlix subscription tiers: `SD`, `HD`, and `UHD`. Each plan has a fixed monthly price and references an existing playback quality through `plan_name`. This foreign key ensures that a plan can only use a quality already defined in the Playback Qualities table.

The plan-to-playback-quality relationship does not, by itself, enforce the quality hierarchy (for example, that an HD subscription can use both SD and HD). That rule remains application or database business logic.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| SPL-01 | Valid SD plan and automatic ID generation | SD plan inserted and plan ID generated | PASS |
| SPL-02 | Valid HD plan | HD plan inserted successfully | PASS |
| SPL-03 | Valid UHD plan | UHD plan inserted successfully | PASS |
| SPL-04 | Duplicate plan name | Duplicate plan name rejected | PASS |
| SPL-05 | Plan name without matching playback quality | Invalid playback quality reference rejected | PASS |
| SPL-06 | Negative monthly price | Negative price rejected | PASS |
| SPL-07 | NULL plan name | NULL plan name rejected | PASS |
| SPL-08 | NULL monthly price | NULL monthly price rejected | PASS |

**Result:** 8/8 tests passed, 0 failures.

Date executed: 3 December 2026

All test data was removed using transaction rollback. The SD, HD, and UHD reference records in Playback Qualities are retained.

---

### Account Subscriptions table

**Test file:** `schema/account_subscriptions_test.sql`

The Account Subscriptions table records the subscription history of each account. Each record references one account and one subscription plan, and stores its start date, optional end date, and status.

The permitted statuses are `TRIAL`, `ACTIVE`, and `CANCELLED`. An end date may remain NULL while a subscription is ongoing, but when supplied it cannot be earlier than the start date. The seven-day trial duration, subscription lifecycle transitions, monthly billing schedule, and cancellation timing are business rules that are not enforced by these table constraints.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| ASUB-01 | Valid TRIAL subscription and automatic ID generation | Trial inserted and subscription ID generated | PASS |
| ASUB-02 | Valid ACTIVE subscription | Active subscription inserted successfully | PASS |
| ASUB-03 | Valid CANCELLED subscription | Cancelled subscription inserted successfully | PASS |
| ASUB-04 | Automatic primary-key generation | Subscription ID generated automatically | PASS |
| ASUB-05 | Nonexistent account ID | Invalid account reference rejected | PASS |
| ASUB-06 | Nonexistent subscription plan ID | Invalid plan reference rejected | PASS |
| ASUB-07 | Invalid subscription status | Unsupported status rejected | PASS |
| ASUB-08 | End date earlier than start date | Invalid date range rejected | PASS |
| ASUB-09 | NULL end date | Ongoing subscription accepted | PASS |
| ASUB-10 | NULL account ID | NULL account ID rejected | PASS |
| ASUB-11 | NULL plan ID | NULL plan ID rejected | PASS |
| ASUB-12 | NULL start date | NULL start date rejected | PASS |
| ASUB-13 | NULL subscription status | NULL status rejected | PASS |

**Result:** 13/13 tests passed, 0 failures.

Date executed: 3 December 2026

All test data was removed using transaction rollback.

---

### Payments table

**Test file:** `schema/payments_test.sql`

The Payments table stores payment records associated with account subscriptions. Each payment references an existing account subscription and records the payment date, amount, applied discount, and payment status.

The permitted payment statuses are `PAID`, `OPEN`, and `FAILED`. Payment amounts and applied discounts cannot be negative. The applied discount defaults to zero when no discount is supplied.

The current table constraints do not enforce the calculation between the subscription price, discount, and final amount charged. Payment retries, the grace period after a failed payment, and account suspension are also handled by business logic rather than these table constraints.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| PAY-01 | Valid PAID payment and automatic ID generation | Payment inserted and payment ID generated | PASS |
| PAY-02 | Valid OPEN payment | OPEN payment inserted successfully | PASS |
| PAY-03 | Valid FAILED payment | FAILED payment inserted successfully | PASS |
| PAY-04 | Automatic primary-key generation | Payment ID generated automatically | PASS |
| PAY-05 | Nonexistent subscription ID | Invalid subscription reference rejected | PASS |
| PAY-06 | Negative payment amount | Negative amount rejected | PASS |
| PAY-07 | Negative applied discount | Negative discount rejected | PASS |
| PAY-08 | Default applied discount | Applied discount defaults to zero | PASS |
| PAY-09 | NULL subscription ID | NULL subscription ID rejected | PASS |
| PAY-10 | NULL payment date | NULL payment date rejected | PASS |
| PAY-11 | NULL payment amount | NULL amount rejected | PASS |
| PAY-12 | NULL applied discount | NULL discount rejected | PASS |
| PAY-13 | NULL payment status | NULL status rejected | PASS |

**Result:** 13/13 tests passed, 0 failures.

Date executed: 3 December 2026

All test data was removed using transaction rollback.


---

### Invitations table

**Test file:** `schema/invitations_test.sql`

The Invitations table stores referral invitations, including the inviter, optional invitee, token hash, invitation status, creation and expiry timestamps, and acceptance timestamp. Invitation token hashes must be unique. The inviter and invitee must be different accounts when an invitee is present.

The permitted statuses are `PENDING`, `ACCEPTED`, and `EXPIRED`. An accepted invitation requires an invitee and an `accepted_at` timestamp, while pending and expired invitations must not have an acceptance timestamp. The expiry timestamp must be later than the creation timestamp.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| INV-01 | Valid PENDING invitation, generated ID and default status | Invitation inserted and default status applied | PASS |
| INV-02 | Valid ACCEPTED invitation | Accepted invitation inserted successfully | PASS |
| INV-03 | Valid EXPIRED invitation | Expired invitation inserted successfully | PASS |
| INV-04 | Invalid invitation status | Unsupported status rejected | PASS |
| INV-05 | Self-invitation | Inviter and invitee being the same account rejected | PASS |
| INV-06 | Expiry equal to creation timestamp | Invalid expiry rejected | PASS |
| INV-07 | ACCEPTED status without invitee | Missing invitee rejected | PASS |
| INV-08 | ACCEPTED status without accepted_at | Missing acceptance timestamp rejected | PASS |
| INV-09 | PENDING status with accepted_at | Invalid acceptance timestamp rejected | PASS |
| INV-10 | EXPIRED status with accepted_at | Invalid acceptance timestamp rejected | PASS |
| INV-11 | Duplicate token hash | Duplicate token hash rejected | PASS |
| INV-12 | Nonexistent inviter account | Invalid inviter foreign key rejected | PASS |
| INV-13a | NULL inviter account | NULL inviter rejected | PASS |
| INV-13b | NULL token hash | NULL token hash rejected | PASS |
| INV-13c | NULL expiry timestamp | NULL expiry rejected | PASS |

**Result:** 15/15 tests passed, 0 failures.

Date executed: 3 December 2026

All test data was removed using transaction rollback.

---

### Account Discounts table

**Test file:** `schema/account_discounts_test.sql`

The Account Discounts table stores referral discounts awarded to accounts. Each discount references an account and an invitation. The `account_id` is unique, so an account can receive only one discount record, while an invitation can be referenced by multiple discount records.

The discount percentage must be greater than zero and cannot exceed 100. The discount end date must be on or after the start date. The permitted statuses are `PENDING`, `ACTIVE`, and `EXPIRED`, with `PENDING` as the default.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| ADIS-01 | Valid insert, generated ID and default status | Discount inserted and default status applied | PASS |
| ADIS-02 | Valid ACTIVE status | ACTIVE discount accepted | PASS |
| ADIS-03 | Repeated invitation reference | Multiple discount records referencing one invitation accepted | PASS |
| ADIS-04 | Duplicate account discount | Duplicate account discount rejected | PASS |
| ADIS-05 | Unsupported discount status | Invalid status rejected | PASS |
| ADIS-06 | Zero percentage | Zero percentage rejected | PASS |
| ADIS-07 | Negative percentage | Negative percentage rejected | PASS |
| ADIS-08 | Percentage above 100 | Percentage above 100 rejected | PASS |
| ADIS-09 | Percentage of 100 | 100 percent accepted | PASS |
| ADIS-10 | End date before start date | Reversed date range rejected | PASS |
| ADIS-11 | Same-day date range | Same-day start and end accepted | PASS |
| ADIS-12 | Nonexistent account ID | Invalid account foreign key rejected | PASS |
| ADIS-13 | Nonexistent invitation ID | Invalid invitation foreign key rejected | PASS |
| ADIS-14 | NULL account ID | NULL account rejected | PASS |
| ADIS-15 | NULL invitation ID | NULL invitation rejected | PASS |
| ADIS-16 | NULL start date | NULL start date rejected | PASS |
| ADIS-16b | NULL end date | NULL end date rejected | PASS |
| ADIS-16c | NULL percentage | NULL percentage rejected | PASS |
| ADIS-16d | NULL status | NULL status rejected | PASS |

**Result:** 19/19 tests passed, 0 failures.

Date executed: 3 December 2026

All test data was removed using transaction rollback.

---

### Verification Tokens table

**Test file:** `schema/verification_tokens_test.sql`

The Verification Tokens table stores account activation and password recovery tokens. Each token is associated with an existing account and has a unique token hash. The permitted token types are `ACTIVATION` and `RECOVERY`. The `created_at` timestamp defaults to the current timestamp, while `used_at` is nullable to represent tokens that have not yet been consumed.

The expiration timestamp must be later than the creation timestamp. If `used_at` is populated, it must be equal to or later than `created_at`. The database constraints validate these timestamp relationships; application logic must additionally check that a token is unexpired and has not already been used before accepting it.

#### Test cases

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| VT-01 | Valid ACTIVATION token, generated ID, default created_at and NULL used_at | Token inserted and defaults/nullable field behave correctly | PASS |
| VT-02 | Valid RECOVERY token | RECOVERY token inserted successfully | PASS |
| VT-03 | Used token with valid used_at timestamp | Used token accepted | PASS |
| VT-04 | Invalid token type | Unsupported token type rejected | PASS |
| VT-05 | Expiration equal to creation timestamp | Equal timestamps rejected | PASS |
| VT-06 | Expiration earlier than creation timestamp | Earlier expiration rejected | PASS |
| VT-07 | used_at earlier than created_at | Invalid used_at rejected | PASS |
| VT-08 | Duplicate token hash | Duplicate hash rejected | PASS |
| VT-09 | Nonexistent account ID | Invalid account foreign key rejected | PASS |
| VT-10 | NULL account_id | NULL account rejected | PASS |
| VT-11 | NULL token_hash | NULL token hash rejected | PASS |
| VT-12 | NULL token_type | NULL token type rejected | PASS |
| VT-13 | NULL created_at | NULL creation timestamp rejected | PASS |
| VT-14 | NULL expires_at | NULL expiration timestamp rejected | PASS |
| VT-15 | NULL used_at for an unused token | NULL used_at accepted | PASS |

**Result:** 15/15 tests passed, 0 failures.

Date executed: 3 December 2026

All test data was removed using transaction rollback.


---

### Employee database views

**Purpose:** The employee views provide role-appropriate access to account, profile, subscription, payment, and viewing-history information. Each view was validated using five checks:

1. **View existence:** Confirm that the view exists.
2. **Expected columns and order:** Confirm the exact column list and order.
3. **Sensitive-data exclusion:** Confirm sensitive account fields (for example, `password_hash`, `failed_login_attempts`, and `blocked_until`) are not exposed.
4. **Source-data consistency:** Compare the view and source-table query in both directions using `EXCEPT`.
5. **Record completeness:** Confirm every applicable source record is represented.

Each test script uses conditional checks, reports successful checks using `RAISE NOTICE`, raises an exception when an expectation fails, and concludes with `ROLLBACK` to avoid retaining test data.

#### Junior Employee Account View

**View:** `junior_employee_account_view`  
**Test file:** `test_junior_employee_account_view.sql`

Provides basic account information and general profile details for Junior Employees.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| JEV-01 | View existence | View exists | PASS |
| JEV-02 | Expected columns and order | Exact expected column list exposed | PASS |
| JEV-03 | Sensitive account fields | Sensitive fields not exposed | PASS |
| JEV-04 | Source-data consistency | View rows match source query bidirectionally | PASS |
| JEV-05 | Record completeness | All applicable source records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Mid-level Employee Account View

**View:** `mid_level_employee_account_view`  
**Test file:** `test_mid_level_employee_account_view.sql`

Provides basic account and general profile details without financial information.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| MEV-01 | View existence | View exists | PASS |
| MEV-02 | Expected columns and order | Exact expected column list exposed | PASS |
| MEV-03 | Sensitive account fields | Sensitive fields not exposed | PASS |
| MEV-04 | Source-data consistency | View rows match source query bidirectionally | PASS |
| MEV-05 | Record completeness | All applicable source records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Mid-level Employee Profile Preferences View

**View:** `mid_level_employee_profile_preferences_view`  
**Test file:** `test_mid_level_employee_profile_preferences_view.sql`

Exposes profile preference settings, including preferred content type and minimum age category.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| MEV-06 | View existence | View exists | PASS |
| MEV-07 | Expected columns and order | Exact expected column list exposed | PASS |
| MEV-08 | Sensitive account fields | Sensitive fields not exposed | PASS |
| MEV-09 | Source-data consistency | View rows match source query bidirectionally | PASS |
| MEV-10 | Record completeness | All applicable preference records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Mid-level Employee Profile Genres View

**View:** `mid_level_employee_profile_genres_view`  
**Test file:** `test_mid_level_employee_profile_genres_view.sql`

Exposes genre preferences associated with profiles.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| MEV-11 | View existence | View exists | PASS |
| MEV-12 | Expected columns and order | Exact expected column list exposed | PASS |
| MEV-13 | Sensitive account fields | Sensitive fields not exposed | PASS |
| MEV-14 | Source-data consistency | View rows match source query bidirectionally | PASS |
| MEV-15 | Record completeness | All applicable profile-genre records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Mid-level Employee Profile Viewing Guidelines View

**View:** `mid_level_employee_profile_viewing_guidelines_view`  
**Test file:** `test_mid_level_employee_profile_viewing_guidelines_view.sql`

Exposes viewing-guideline settings configured for profiles, including whether each guideline is excluded.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| MEV-16 | View existence | View exists | PASS |
| MEV-17 | Expected columns and order | Exact expected column list exposed | PASS |
| MEV-18 | Sensitive account fields | Sensitive fields not exposed | PASS |
| MEV-19 | Source-data consistency | View rows match source query bidirectionally | PASS |
| MEV-20 | Record completeness | All applicable profile-guideline records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Senior Employee Subscription View

**View:** `senior_employee_subscription_view`  
**Test file:** `test_senior_employee_subscription_view.sql`

Exposes account and subscription details, including plan, price, dates, and status.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| SEV-01 | View existence | View exists | PASS |
| SEV-02 | Expected columns and order | Exact expected column list exposed | PASS |
| SEV-03 | Sensitive account fields | Sensitive fields not exposed | PASS |
| SEV-04 | Source-data consistency | View rows match source query bidirectionally | PASS |
| SEV-05 | Record completeness | All applicable subscription records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Senior Employee Payment View

**View:** `senior_employee_payment_view`  
**Test file:** `test_senior_employee_payment_view.sql`

Exposes payment date, amount, applied discount, and payment status for the Senior Employee role.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| SEV-06 | View existence | View exists | PASS |
| SEV-07 | Expected columns and order | Exact expected column list exposed | PASS |
| SEV-08 | Sensitive account fields | Sensitive fields not exposed | PASS |
| SEV-09 | Source-data consistency | View rows match source query bidirectionally | PASS |
| SEV-10 | Record completeness | All applicable payment records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Senior Employee Viewing History View

**View:** `senior_employee_viewing_history_view`  
**Test file:** `test_senior_employee_viewing_history_view.sql`

Exposes account and profile information linked to extensive viewing-history details, including title, optional episode, viewing start time, duration watched, completion status, playback position, and auto-continue setting. The episode join is optional because films do not require an episode record.

| Test ID | Description | Expected result | Status |
|---|---|---|---|
| SEV-11 | View existence | View exists | PASS |
| SEV-12 | Expected columns and order | Exact expected column list exposed | PASS |
| SEV-13 | Sensitive account fields | Sensitive fields not exposed | PASS |
| SEV-14 | Source-data consistency | View rows match source query bidirectionally | PASS |
| SEV-15 | Record completeness | All applicable viewing-history records represented | PASS |

**Result:** 5/5 tests passed, 0 failures.

#### Employee views overall results

| View | Tests performed | Passed | Failed |
|---|---:|---:|---:|
| Junior Employee Account View | 5 | 5 | 0 |
| Mid-level Employee Account View | 5 | 5 | 0 |
| Mid-level Employee Profile Preferences View | 5 | 5 | 0 |
| Mid-level Employee Profile Genres View | 5 | 5 | 0 |
| Mid-level Employee Profile Viewing Guidelines View | 5 | 5 | 0 |
| Senior Employee Subscription View | 5 | 5 | 0 |
| Senior Employee Payment View | 5 | 5 | 0 |
| Senior Employee Viewing History View | 5 | 5 | 0 |
| **Total** | **40** | **40** | **0** |

**Overall result: 40/40 employee-view tests passed.**

These tests validate view outputs and data consistency. They do not independently prove database-role privileges; permissions and access restrictions require separate security tests.

---

### Trigger tests

#### Remove Completed Titles from Watchlist

The trigger `trg_remove_completed_title_from_watchlist` is attached to the `viewing_histories` table and executes after INSERT or UPDATE operations. Its function, `remove_completed_title_from_watchlist()`, automatically removes a film from a profile's watchlist when its viewing history is completed. For series, the watchlist entry is removed only after every episode belonging to the series has a completed viewing-history record for that profile.

The trigger registration was verified through `information_schema.triggers`. Both event types were confirmed:

| Trigger event | Table | Timing | Result |
|---|---|---|---|
| INSERT | `viewing_histories` | AFTER | PASS |
| UPDATE | `viewing_histories` | AFTER | PASS |

The behavioral test script is:

`triggers/remove_completed_titles_from_watchlist_test.sql`

| Test ID | Scenario | Expected behaviour | Result |
|---|---|---|---|
| TRG-WL-01 | Viewing history for a film is incomplete | Film remains on the watchlist | PASS |
| TRG-WL-02 | Film viewing history is updated to completed | Film is removed from the watchlist | PASS |
| TRG-WL-03 | Completed film viewing history is inserted | Film is removed from the watchlist | PASS |
| TRG-WL-04 | Only one episode of a series is completed | Series remains on the watchlist | PASS |
| TRG-WL-05 | All episodes of a series are completed | Series is removed from the watchlist | PASS |
| **Total** | **5 tests** | | **5 PASS, 0 FAIL** |

The test script runs inside a transaction and ends with `ROLLBACK`, ensuring the temporary test records do not persist.

**Result: 5/5 trigger tests passed.**

---

#### Validate Viewing History Episode-Series Integrity

The trigger `trg_validate_viewing_history_episode` is attached to `viewing_histories` and executes before INSERT or UPDATE operations. Its function, `validate_viewing_history_episode()`, checks that an episode referenced by a viewing-history record belongs to the series identified by that record's `title_id`. A NULL `episode_id` is accepted, supporting film viewing-history records.

**Test file:** `triggers/validate_viewing_history_episode_test.sql`

| Test ID | Scenario | Expected behaviour | Result |
|---|---|---|---|
| VH-INT-01 | Episode belongs to the correct series | Record accepted | PASS |
| VH-INT-02 | Film record has NULL episode ID | Record accepted | PASS |
| VH-INT-03 | Insert references episode from another series | Insert rejected | PASS |
| VH-INT-04 | Update references episode from another series | Update rejected | PASS |
| **Total** | **4 tests** | | **4 PASS, 0 FAIL** |

Tests run in a transaction and end with `ROLLBACK`.

**Result: 4/4 trigger tests passed.**

---

### Stored procedure tests

#### Activate Invitation Discounts

The procedure `activate_invitation_discounts(p_invitation_id BIGINT)` activates the pending discount records associated with an accepted invitation for both the inviter and invitee. It checks that the invitation is accepted, that both required discount records exist, and that both discounts are pending before activating them atomically.

**Test file:** `procedures/activate_invitation_discounts_test.sql`

| Test ID | Scenario | Expected behaviour | Result |
|---|---|---|---|
| PROC-ADIS-01 | Both eligible discounts are pending | Both discounts activated | PASS |
| PROC-ADIS-02 | Invitation ID does not exist | Request rejected | PASS |
| PROC-ADIS-03 | Invitation is not accepted | Request rejected | PASS |
| PROC-ADIS-04 | Required discount record is missing | Request rejected without activation | PASS |
| PROC-ADIS-05 | One discount is not pending | Request rejected without partial activation | PASS |
| **Total** | **5 tests** | | **5 PASS, 0 FAIL** |

Tests run in a transaction and end with `ROLLBACK`.

**Result: 5/5 stored procedure tests passed.**

---

### Overall test results

The following tables have been tested so far:

| Table | Tests performed | Passed | Failed |
|---|---:|---:|---:|
| Accounts | 8 | 8 | 0 |
| Age Categories | 8 | 8 | 0 |
| Profiles | 11 | 11 | 0 |
| Titles | 10 | 10 | 0 |
| Films | 8 | 8 | 0 |
| Series | 4 | 4 | 0 |
| Seasons | 9 | 9 | 0 |
| Episodes | 12 | 12 | 0 |
| Viewing Guidelines | 9 | 9 | 0 |
| Genres | 9 | 9 | 0 |
| Playback Qualities | 8 | 8 | 0 |
| Title Viewing Guidelines | 8 | 8 | 0 |
| Title Genres | 8 | 8 | 0 |
| Title Playback Qualities | 8 | 8 | 0 |
| Profile Preferences | 12 | 12 | 0 |
| Profile Genres | 8 | 8 | 0 |
| Profile Viewing Guidelines | 10 | 10 | 0 |
| Viewing Histories | 17 | 17 | 0 |
| Watchlists | 9 | 9 | 0 |
| Subscription Plans | 8 | 8 | 0 |
| Account Subscriptions | 13 | 13 | 0 |
| Payments | 13 | 13 | 0 |
| Invitations | 15 | 15 | 0 |
| Account Discounts | 19 | 19 | 0 |
| **Schema tests subtotal** | **259** | **259** | **0** |
| Employee Views | 40 | 40 | 0 |
| Watchlist Completion Trigger | 5 | 5 | 0 |
| Viewing History Episode-Series Integrity Trigger | 4 | 4 | 0 |
| Invitation Discounts Stored Procedure | 5 | 5 | 0 |
| **Total** | **313** | **313** | **0** |

**Overall result: 313/313 tests passed (259 schema tests + 40 employee-view tests + 9 trigger tests + 5 stored procedure tests).**

All currently completed schema tests have passed. Testing will continue as additional database components are implemented.

---

## 6. Test safety

Test data should not unnecessarily remain in the development database.

Whenever possible, tests are executed within a transaction and concluded with `ROLLBACK`. This removes test data created during the test execution.

Database sequence values may still advance after rollback. Gaps in generated IDs are therefore expected and do not indicate missing records or database corruption.

Tests should not use real user credentials or sensitive personal data.

---

## 7. Future testing

Testing will expand alongside database implementation.

Planned coverage includes:

- Table and relationship integrity
- Profile age restrictions and preferences
- Content and genre relationships
- Subscription and payment relationships
- Referral discount logic (the invitation discount activation procedure has initial coverage)
- Trigger behaviour (watchlist completion and episode-series consistency triggers have initial coverage)
- Additional stored procedures and functions
- Employee access and API database permissions
- Additional view correctness and access-restriction testing (the current employee views have passed their initial validation suite)

The testing documentation will be updated as new database components are implemented and verified.