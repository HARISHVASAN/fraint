import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import { revalidateTag, revalidatePath } from 'next/cache';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || session.user.role !== 'admin') {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const { tag, path, secret } = body;

    // Verify secret token for security
    if (secret !== process.env.REVALIDATE_SECRET) {
      return errorResponse('Invalid revalidation secret', 401);
    }

    const results = [];

    // Revalidate by tag
    if (tag) {
      try {
        revalidateTag(tag);
        results.push(`Tag "${tag}" revalidated successfully`);
      } catch (error) {
        results.push(`Failed to revalidate tag "${tag}": ${error}`);
      }
    }

    // Revalidate by path
    if (path) {
      try {
        revalidatePath(path);
        results.push(`Path "${path}" revalidated successfully`);
      } catch (error) {
        results.push(`Failed to revalidate path "${path}": ${error}`);
      }
    }

    // If no specific tag or path provided, revalidate common cache tags
    if (!tag && !path) {
      const commonTags = ['dashboard', 'schedule', 'assignments', 'attendance'];
      
      for (const commonTag of commonTags) {
        try {
          revalidateTag(commonTag);
          results.push(`Tag "${commonTag}" revalidated successfully`);
        } catch (error) {
          results.push(`Failed to revalidate tag "${commonTag}": ${error}`);
        }
      }
    }

    return successResponse({
      results,
      timestamp: new Date().toISOString(),
    }, 'Revalidation completed');
  } catch (error) {
    console.error('Revalidation error:', error);
    return serverErrorResponse('Failed to revalidate cache');
  }
}


