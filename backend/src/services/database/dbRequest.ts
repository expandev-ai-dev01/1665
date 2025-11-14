import sql from 'mssql';
import { getPool } from '@/instances/database';

export enum ExpectedReturn {
  None = 'None',
  Single = 'Single',
  Multi = 'Multi',
}

export interface IRecordSet<T = any> extends Array<T> {
  columns: any;
  recordset: T[];
}

export async function dbRequest(
  routine: string,
  parameters: { [key: string]: any },
  expectedReturn: ExpectedReturn,
  transaction?: sql.Transaction,
  resultSetNames?: string[]
): Promise<any> {
  const pool = await getPool();
  const request = transaction ? new sql.Request(transaction) : pool.request();

  // Add parameters to request
  Object.keys(parameters).forEach((key) => {
    request.input(key, parameters[key]);
  });

  // Execute stored procedure
  const result = await request.execute(routine);

  // Handle return based on expected type
  switch (expectedReturn) {
    case ExpectedReturn.None:
      return null;

    case ExpectedReturn.Single:
      return result.recordset && result.recordset.length > 0 ? result.recordset[0] : null;

    case ExpectedReturn.Multi:
      if (resultSetNames && resultSetNames.length > 0) {
        const namedResults: { [key: string]: IRecordSet } = {};
        resultSetNames.forEach((name, index) => {
          namedResults[name] = result.recordsets[index] as IRecordSet;
        });
        return namedResults;
      }
      return result.recordsets as IRecordSet<any>[];

    default:
      return result.recordset;
  }
}

export async function beginTransaction(): Promise<sql.Transaction> {
  const pool = await getPool();
  const transaction = new sql.Transaction(pool);
  await transaction.begin();
  return transaction;
}

export async function commitTransaction(transaction: sql.Transaction): Promise<void> {
  await transaction.commit();
}

export async function rollbackTransaction(transaction: sql.Transaction): Promise<void> {
  await transaction.rollback();
}
