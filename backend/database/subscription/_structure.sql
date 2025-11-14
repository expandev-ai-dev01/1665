/**
 * @schema subscription
 * Subscription schema - account management and multi-tenancy
 */
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'subscription')
BEGIN
  EXEC('CREATE SCHEMA [subscription]');
END;
GO

/**
 * @table account Account information for multi-tenancy
 * @multitenancy false
 * @softDelete true
 * @alias acc
 */
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'account' AND schema_id = SCHEMA_ID('subscription'))
BEGIN
  CREATE TABLE [subscription].[account] (
    [idAccount] INTEGER IDENTITY(1, 1) NOT NULL,
    [name] NVARCHAR(100) NOT NULL,
    [description] NVARCHAR(500) NOT NULL DEFAULT (''),
    [active] BIT NOT NULL DEFAULT (1),
    [dateCreated] DATETIME2 NOT NULL DEFAULT (GETUTCDATE()),
    [dateModified] DATETIME2 NOT NULL DEFAULT (GETUTCDATE()),
    [deleted] BIT NOT NULL DEFAULT (0)
  );
END;
GO

/**
 * @primaryKey pkAccount
 * @keyType Object
 */
IF NOT EXISTS (SELECT * FROM sys.key_constraints WHERE name = 'pkAccount' AND parent_object_id = OBJECT_ID('[subscription].[account]'))
BEGIN
  ALTER TABLE [subscription].[account]
  ADD CONSTRAINT [pkAccount] PRIMARY KEY CLUSTERED ([idAccount]);
END;
GO

/**
 * @index ixAccount_Active Active accounts lookup
 * @type Search
 * @filter Active non-deleted accounts
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixAccount_Active' AND object_id = OBJECT_ID('[subscription].[account]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixAccount_Active]
  ON [subscription].[account]([active])
  WHERE [deleted] = 0;
END;
GO