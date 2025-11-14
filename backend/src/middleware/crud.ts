import { Request } from 'express';
import { z } from 'zod';
import { ApiError } from './error';

export interface ValidationResult<T = any> {
  credential: {
    idAccount: number;
    idUser: number;
  };
  params?: T;
  body?: T;
  query?: T;
}

export interface SecurityCheck {
  securable: string;
  permission: 'CREATE' | 'READ' | 'UPDATE' | 'DELETE';
}

export class CrudController {
  private securityChecks: SecurityCheck[];

  constructor(securityChecks: SecurityCheck[]) {
    this.securityChecks = securityChecks;
  }

  async validateSecurity(req: Request): Promise<ValidationResult> {
    // Placeholder for security validation
    // Will be implemented with actual authentication
    const credential = {
      idAccount: 1,
      idUser: 1,
    };

    return { credential };
  }

  async create<T>(
    req: Request,
    schema?: z.ZodSchema<T>
  ): Promise<[ValidationResult<T> | undefined, ApiError | undefined]> {
    try {
      const credential = await this.validateSecurity(req);

      if (schema) {
        const body = await schema.parseAsync(req.body);
        return [{ ...credential, body }, undefined];
      }

      return [credential, undefined];
    } catch (error: any) {
      return [
        undefined,
        {
          name: 'ValidationError',
          message: error.message || 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_ERROR',
          details: error.errors,
        },
      ];
    }
  }

  async read<T>(
    req: Request,
    schema?: z.ZodSchema<T>
  ): Promise<[ValidationResult<T> | undefined, ApiError | undefined]> {
    try {
      const credential = await this.validateSecurity(req);

      if (schema) {
        const params = await schema.parseAsync(req.params);
        return [{ ...credential, params }, undefined];
      }

      return [credential, undefined];
    } catch (error: any) {
      return [
        undefined,
        {
          name: 'ValidationError',
          message: error.message || 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_ERROR',
          details: error.errors,
        },
      ];
    }
  }

  async update<T>(
    req: Request,
    schema?: z.ZodSchema<T>
  ): Promise<[ValidationResult<T> | undefined, ApiError | undefined]> {
    try {
      const credential = await this.validateSecurity(req);

      if (schema) {
        const body = await schema.parseAsync(req.body);
        const params = req.params;
        return [{ ...credential, body, params }, undefined];
      }

      return [credential, undefined];
    } catch (error: any) {
      return [
        undefined,
        {
          name: 'ValidationError',
          message: error.message || 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_ERROR',
          details: error.errors,
        },
      ];
    }
  }

  async delete<T>(
    req: Request,
    schema?: z.ZodSchema<T>
  ): Promise<[ValidationResult<T> | undefined, ApiError | undefined]> {
    try {
      const credential = await this.validateSecurity(req);

      if (schema) {
        const params = await schema.parseAsync(req.params);
        return [{ ...credential, params }, undefined];
      }

      return [credential, undefined];
    } catch (error: any) {
      return [
        undefined,
        {
          name: 'ValidationError',
          message: error.message || 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_ERROR',
          details: error.errors,
        },
      ];
    }
  }

  async list<T>(
    req: Request,
    schema?: z.ZodSchema<T>
  ): Promise<[ValidationResult<T> | undefined, ApiError | undefined]> {
    try {
      const credential = await this.validateSecurity(req);

      if (schema) {
        const query = await schema.parseAsync(req.query);
        return [{ ...credential, query }, undefined];
      }

      return [credential, undefined];
    } catch (error: any) {
      return [
        undefined,
        {
          name: 'ValidationError',
          message: error.message || 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_ERROR',
          details: error.errors,
        },
      ];
    }
  }
}

export function successResponse<T>(data: T, metadata?: any) {
  return {
    success: true,
    data,
    metadata: {
      ...metadata,
      timestamp: new Date().toISOString(),
    },
  };
}

export function errorResponse(message: string, code?: string, details?: any) {
  return {
    success: false,
    error: {
      code: code || 'ERROR',
      message,
      details,
    },
    timestamp: new Date().toISOString(),
  };
}
