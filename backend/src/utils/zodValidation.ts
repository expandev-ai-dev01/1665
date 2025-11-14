import { z } from 'zod';

// String validators
export const zString = z.string().min(1);
export const zNullableString = (maxLength?: number) => {
  let schema = z.string();
  if (maxLength) {
    schema = schema.max(maxLength);
  }
  return schema.nullable();
};

// Name validators
export const zName = z.string().min(1).max(200);
export const zNullableName = z.string().max(200).nullable();

// Description validators
export const zDescription = z.string().min(1).max(500);
export const zNullableDescription = z.string().max(500).nullable();

// Email validator
export const zEmail = z.string().email().max(255);
export const zNullableEmail = z.string().email().max(255).nullable();

// Number validators
export const zNumber = z.number();
export const zPositiveNumber = z.number().positive();
export const zNullableNumber = z.number().nullable();

// Integer validators
export const zInteger = z.number().int();
export const zPositiveInteger = z.number().int().positive();

// Foreign key validators
export const zFK = z.number().int().positive();
export const zNullableFK = z.number().int().positive().nullable();

// Boolean validators
export const zBit = z.union([z.literal(0), z.literal(1)]);
export const zBoolean = z.boolean();

// Date validators
export const zDate = z.date();
export const zDateString = z.string().datetime();
export const zNullableDate = z.date().nullable();
export const zNullableDateString = z.string().datetime().nullable();
