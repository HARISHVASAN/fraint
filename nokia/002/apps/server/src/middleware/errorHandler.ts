import { Request, Response, NextFunction } from 'express';
import { ErrorResponse } from '../types';

export const errorHandler = (
  error: Error,
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  console.error('Error:', error);

  const errorResponse: ErrorResponse = {
    success: false,
    error: error.name || 'Internal Server Error',
    message: error.message || 'An unexpected error occurred',
    statusCode: 500,
  };

  // Handle specific error types
  if (error.name === 'ValidationError') {
    errorResponse.statusCode = 400;
    errorResponse.error = 'Validation Error';
  } else if (error.name === 'UnauthorizedError') {
    errorResponse.statusCode = 401;
    errorResponse.error = 'Unauthorized';
  } else if (error.name === 'ForbiddenError') {
    errorResponse.statusCode = 403;
    errorResponse.error = 'Forbidden';
  } else if (error.name === 'NotFoundError') {
    errorResponse.statusCode = 404;
    errorResponse.error = 'Not Found';
  }

  res.status(errorResponse.statusCode).json(errorResponse);
};
