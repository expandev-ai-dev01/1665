/**
 * @schema security
 * Security schema - authentication and authorization
 */
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'security')
BEGIN
  EXEC('CREATE SCHEMA [security]');
END;
GO

/**
 * @table user User account information
 * @multitenancy true
 * @softDelete true
 * @alias usr
 */
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'user' AND schema_id = SCHEMA_ID('security'))
BEGIN
  CREATE TABLE [security].[user] (
    [idUser] INTEGER IDENTITY(1, 1) NOT NULL,
    [idAccount] INTEGER NOT NULL,
    [email] NVARCHAR(255) NOT NULL,
    [passwordHash] VARCHAR(255) NOT NULL,
    [name] NVARCHAR(100) NOT NULL,
    [failedLoginAttempts] INTEGER NOT NULL DEFAULT (0),
    [accountLockedUntil] DATETIME2 NULL,
    [lastLoginDate] DATETIME2 NULL,
    [lastLoginIp] VARCHAR(45) NULL,
    [lastLoginUserAgent] NVARCHAR(500) NULL,
    [dateCreated] DATETIME2 NOT NULL DEFAULT (GETUTCDATE()),
    [dateModified] DATETIME2 NOT NULL DEFAULT (GETUTCDATE()),
    [deleted] BIT NOT NULL DEFAULT (0)
  );
END;
GO

/**
 * @primaryKey pkUser
 * @keyType Object
 */
IF NOT EXISTS (SELECT * FROM sys.key_constraints WHERE name = 'pkUser' AND parent_object_id = OBJECT_ID('[security].[user]'))
BEGIN
  ALTER TABLE [security].[user]
  ADD CONSTRAINT [pkUser] PRIMARY KEY CLUSTERED ([idUser]);
END;
GO

/**
 * @foreignKey fkUser_Account Multi-tenancy account isolation
 * @target subscription.account
 * @tenancy true
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkUser_Account' AND parent_object_id = OBJECT_ID('[security].[user]'))
BEGIN
  ALTER TABLE [security].[user]
  ADD CONSTRAINT [fkUser_Account] FOREIGN KEY ([idAccount])
  REFERENCES [subscription].[account]([idAccount]);
END;
GO

/**
 * @index ixUser_Account Multi-tenancy account filtering
 * @type ForeignKey
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixUser_Account' AND object_id = OBJECT_ID('[security].[user]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixUser_Account]
  ON [security].[user]([idAccount])
  WHERE [deleted] = 0;
END;
GO

/**
 * @index uqUser_Account_Email Unique email per account
 * @type Search
 * @unique true
 * @filter Active users only
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'uqUser_Account_Email' AND object_id = OBJECT_ID('[security].[user]'))
BEGIN
  CREATE UNIQUE NONCLUSTERED INDEX [uqUser_Account_Email]
  ON [security].[user]([idAccount], [email])
  WHERE [deleted] = 0;
END;
GO

/**
 * @table userSession Active user sessions
 * @multitenancy true
 * @softDelete false
 * @alias usrSes
 */
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'userSession' AND schema_id = SCHEMA_ID('security'))
BEGIN
  CREATE TABLE [security].[userSession] (
    [idSession] INTEGER IDENTITY(1, 1) NOT NULL,
    [idAccount] INTEGER NOT NULL,
    [idUser] INTEGER NOT NULL,
    [sessionToken] VARCHAR(500) NOT NULL,
    [ipAddress] VARCHAR(45) NOT NULL,
    [userAgent] NVARCHAR(500) NOT NULL,
    [rememberMe] BIT NOT NULL DEFAULT (0),
    [expiresAt] DATETIME2 NOT NULL,
    [lastActivity] DATETIME2 NOT NULL DEFAULT (GETUTCDATE()),
    [dateCreated] DATETIME2 NOT NULL DEFAULT (GETUTCDATE())
  );
END;
GO

/**
 * @primaryKey pkUserSession
 * @keyType Object
 */
IF NOT EXISTS (SELECT * FROM sys.key_constraints WHERE name = 'pkUserSession' AND parent_object_id = OBJECT_ID('[security].[userSession]'))
BEGIN
  ALTER TABLE [security].[userSession]
  ADD CONSTRAINT [pkUserSession] PRIMARY KEY CLUSTERED ([idSession]);
END;
GO

/**
 * @foreignKey fkUserSession_Account Multi-tenancy account isolation
 * @target subscription.account
 * @tenancy true
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkUserSession_Account' AND parent_object_id = OBJECT_ID('[security].[userSession]'))
BEGIN
  ALTER TABLE [security].[userSession]
  ADD CONSTRAINT [fkUserSession_Account] FOREIGN KEY ([idAccount])
  REFERENCES [subscription].[account]([idAccount]);
END;
GO

/**
 * @foreignKey fkUserSession_User User reference
 * @target security.user
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkUserSession_User' AND parent_object_id = OBJECT_ID('[security].[userSession]'))
BEGIN
  ALTER TABLE [security].[userSession]
  ADD CONSTRAINT [fkUserSession_User] FOREIGN KEY ([idUser])
  REFERENCES [security].[user]([idUser]);
END;
GO

/**
 * @index ixUserSession_Account Multi-tenancy account filtering
 * @type ForeignKey
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixUserSession_Account' AND object_id = OBJECT_ID('[security].[userSession]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixUserSession_Account]
  ON [security].[userSession]([idAccount]);
END;
GO

/**
 * @index ixUserSession_Account_User User session lookup
 * @type Search
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixUserSession_Account_User' AND object_id = OBJECT_ID('[security].[userSession]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixUserSession_Account_User]
  ON [security].[userSession]([idAccount], [idUser])
  INCLUDE ([expiresAt], [lastActivity]);
END;
GO

/**
 * @index uqUserSession_Token Unique session token
 * @type Search
 * @unique true
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'uqUserSession_Token' AND object_id = OBJECT_ID('[security].[userSession]'))
BEGIN
  CREATE UNIQUE NONCLUSTERED INDEX [uqUserSession_Token]
  ON [security].[userSession]([sessionToken]);
END;
GO

/**
 * @table loginAttempt Login attempt tracking
 * @multitenancy true
 * @softDelete false
 * @alias logAtt
 */
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'loginAttempt' AND schema_id = SCHEMA_ID('security'))
BEGIN
  CREATE TABLE [security].[loginAttempt] (
    [idLoginAttempt] INTEGER IDENTITY(1, 1) NOT NULL,
    [idAccount] INTEGER NOT NULL,
    [idUser] INTEGER NULL,
    [email] NVARCHAR(255) NOT NULL,
    [ipAddress] VARCHAR(45) NOT NULL,
    [userAgent] NVARCHAR(500) NOT NULL,
    [attemptStatus] INTEGER NOT NULL,
    [attemptDate] DATETIME2 NOT NULL DEFAULT (GETUTCDATE())
  );
END;
GO

/**
 * @primaryKey pkLoginAttempt
 * @keyType Object
 */
IF NOT EXISTS (SELECT * FROM sys.key_constraints WHERE name = 'pkLoginAttempt' AND parent_object_id = OBJECT_ID('[security].[loginAttempt]'))
BEGIN
  ALTER TABLE [security].[loginAttempt]
  ADD CONSTRAINT [pkLoginAttempt] PRIMARY KEY CLUSTERED ([idLoginAttempt]);
END;
GO

/**
 * @foreignKey fkLoginAttempt_Account Multi-tenancy account isolation
 * @target subscription.account
 * @tenancy true
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkLoginAttempt_Account' AND parent_object_id = OBJECT_ID('[security].[loginAttempt]'))
BEGIN
  ALTER TABLE [security].[loginAttempt]
  ADD CONSTRAINT [fkLoginAttempt_Account] FOREIGN KEY ([idAccount])
  REFERENCES [subscription].[account]([idAccount]);
END;
GO

/**
 * @foreignKey fkLoginAttempt_User User reference (nullable)
 * @target security.user
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkLoginAttempt_User' AND parent_object_id = OBJECT_ID('[security].[loginAttempt]'))
BEGIN
  ALTER TABLE [security].[loginAttempt]
  ADD CONSTRAINT [fkLoginAttempt_User] FOREIGN KEY ([idUser])
  REFERENCES [security].[user]([idUser]);
END;
GO

/**
 * @check chkLoginAttempt_Status Login attempt status values
 * @enum {0} Success
 * @enum {1} Email not found
 * @enum {2} Incorrect password
 * @enum {3} Account locked
 */
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'chkLoginAttempt_Status' AND parent_object_id = OBJECT_ID('[security].[loginAttempt]'))
BEGIN
  ALTER TABLE [security].[loginAttempt]
  ADD CONSTRAINT [chkLoginAttempt_Status] CHECK ([attemptStatus] BETWEEN 0 AND 3);
END;
GO

/**
 * @index ixLoginAttempt_Account Multi-tenancy account filtering
 * @type ForeignKey
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixLoginAttempt_Account' AND object_id = OBJECT_ID('[security].[loginAttempt]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixLoginAttempt_Account]
  ON [security].[loginAttempt]([idAccount]);
END;
GO

/**
 * @index ixLoginAttempt_Account_Email_Date Failed login tracking
 * @type Performance
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixLoginAttempt_Account_Email_Date' AND object_id = OBJECT_ID('[security].[loginAttempt]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixLoginAttempt_Account_Email_Date]
  ON [security].[loginAttempt]([idAccount], [email], [attemptDate])
  INCLUDE ([attemptStatus]);
END;
GO

/**
 * @table sessionRevocation Revoked session tokens
 * @multitenancy true
 * @softDelete false
 * @alias sesRev
 */
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'sessionRevocation' AND schema_id = SCHEMA_ID('security'))
BEGIN
  CREATE TABLE [security].[sessionRevocation] (
    [idRevocation] INTEGER IDENTITY(1, 1) NOT NULL,
    [idAccount] INTEGER NOT NULL,
    [idUser] INTEGER NOT NULL,
    [sessionToken] VARCHAR(500) NOT NULL,
    [revocationType] INTEGER NOT NULL,
    [revocationDate] DATETIME2 NOT NULL DEFAULT (GETUTCDATE())
  );
END;
GO

/**
 * @primaryKey pkSessionRevocation
 * @keyType Object
 */
IF NOT EXISTS (SELECT * FROM sys.key_constraints WHERE name = 'pkSessionRevocation' AND parent_object_id = OBJECT_ID('[security].[sessionRevocation]'))
BEGIN
  ALTER TABLE [security].[sessionRevocation]
  ADD CONSTRAINT [pkSessionRevocation] PRIMARY KEY CLUSTERED ([idRevocation]);
END;
GO

/**
 * @foreignKey fkSessionRevocation_Account Multi-tenancy account isolation
 * @target subscription.account
 * @tenancy true
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkSessionRevocation_Account' AND parent_object_id = OBJECT_ID('[security].[sessionRevocation]'))
BEGIN
  ALTER TABLE [security].[sessionRevocation]
  ADD CONSTRAINT [fkSessionRevocation_Account] FOREIGN KEY ([idAccount])
  REFERENCES [subscription].[account]([idAccount]);
END;
GO

/**
 * @foreignKey fkSessionRevocation_User User reference
 * @target security.user
 */
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fkSessionRevocation_User' AND parent_object_id = OBJECT_ID('[security].[sessionRevocation]'))
BEGIN
  ALTER TABLE [security].[sessionRevocation]
  ADD CONSTRAINT [fkSessionRevocation_User] FOREIGN KEY ([idUser])
  REFERENCES [security].[user]([idUser]);
END;
GO

/**
 * @check chkSessionRevocation_Type Revocation type values
 * @enum {0} Manual logout
 * @enum {1} Token expired
 * @enum {2} Admin forced
 * @enum {3} Inactivity timeout
 */
IF NOT EXISTS (SELECT * FROM sys.check_constraints WHERE name = 'chkSessionRevocation_Type' AND parent_object_id = OBJECT_ID('[security].[sessionRevocation]'))
BEGIN
  ALTER TABLE [security].[sessionRevocation]
  ADD CONSTRAINT [chkSessionRevocation_Type] CHECK ([revocationType] BETWEEN 0 AND 3);
END;
GO

/**
 * @index ixSessionRevocation_Token Token revocation lookup
 * @type Search
 */
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ixSessionRevocation_Token' AND object_id = OBJECT_ID('[security].[sessionRevocation]'))
BEGIN
  CREATE NONCLUSTERED INDEX [ixSessionRevocation_Token]
  ON [security].[sessionRevocation]([sessionToken]);
END;
GO