package com.example.demo.exception;

import com.example.demo.controller.CatalogueController;
import com.example.demo.controller.ProfileController;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

/**
 * Turns exceptions from Member 4's endpoints into consistent RFC 9457 error responses.
 * Scoped to these controllers for now; once the team adds a global handler,
 * these methods can move there and this class can be deleted.
 */
@RestControllerAdvice(assignableTypes = {ProfileController.class, CatalogueController.class})
public class ProfileExceptionHandler
{
    @ExceptionHandler(ResourceNotFoundException.class)
    public ProblemDetail handleNotFound(ResourceNotFoundException exception)
    {
        return this.problem(HttpStatus.NOT_FOUND, "Resource not found", exception.getMessage());
    }

    @ExceptionHandler(ConflictException.class)
    public ProblemDetail handleConflict(ConflictException exception)
    {
        return this.problem(HttpStatus.CONFLICT, "Conflict", exception.getMessage());
    }

    @ExceptionHandler(InvalidInputException.class)
    public ProblemDetail handleInvalidInput(InvalidInputException exception)
    {
        ProblemDetail problem = this.problem(HttpStatus.BAD_REQUEST, "Validation failed", exception.getMessage());
        problem.setProperty("errors", exception.getFieldErrors());

        return problem;
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ProblemDetail handleUnreadableBody(HttpMessageNotReadableException exception)
    {
        return this.problem(HttpStatus.BAD_REQUEST, "Malformed request",
                "The request body is missing or is not valid JSON.");
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ProblemDetail handleTypeMismatch(MethodArgumentTypeMismatchException exception)
    {
        return this.problem(HttpStatus.BAD_REQUEST, "Invalid parameter",
                "'" + exception.getName() + "' must be a whole number.");
    }

    private ProblemDetail problem(HttpStatus status, String title, String detail)
    {
        ProblemDetail problem = ProblemDetail.forStatusAndDetail(status, detail);
        problem.setTitle(title);

        return problem;
    }
}
