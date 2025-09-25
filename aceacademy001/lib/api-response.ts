import { NextResponse } from 'next/server';

export interface ApiResponse<T = any> {
  ok: boolean;
  data?: T;
  error?: string;
  message?: string;
}

export function successResponse<T>(data: T, message?: string): NextResponse<ApiResponse<T>> {
  return NextResponse.json({
    ok: true,
    data,
    message,
  });
}

export function errorResponse(error: string, status: number = 400): NextResponse<ApiResponse> {
  return NextResponse.json({
    ok: false,
    error,
  }, { status });
}

export function serverErrorResponse(error: string = 'Internal server error'): NextResponse<ApiResponse> {
  return NextResponse.json({
    ok: false,
    error,
  }, { status: 500 });
}


