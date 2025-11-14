/**
 * @load account
 */
IF NOT EXISTS (SELECT * FROM [subscription].[account] WHERE [idAccount] = 1)
BEGIN
  SET IDENTITY_INSERT [subscription].[account] ON;
  
  INSERT INTO [subscription].[account]
  ([idAccount], [name], [description], [active])
  VALUES
  (1, 'Default Account', 'Default system account for SafeLogin', 1);
  
  SET IDENTITY_INSERT [subscription].[account] OFF;
END;
GO