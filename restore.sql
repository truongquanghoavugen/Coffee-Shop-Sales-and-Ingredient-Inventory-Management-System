-- [5.4] Sao lưu & Phục hồi trên Docker Linux (/var/opt/mssql/data/)
BACKUP DATABASE QuanLyQuanCaPhe
TO DISK = N'/var/opt/mssql/data/QuanLyQuanCaPhe_Full.bak'
WITH FORMAT, INIT, NAME = N'Full Backup QuanLyQuanCaPhe';
GO

BACKUP DATABASE QuanLyQuanCaPhe
TO DISK = N'/var/opt/mssql/data/QuanLyQuanCaPhe_Diff.bak'
WITH DIFFERENTIAL, INIT, NAME = N'Differential Backup QuanLyQuanCaPhe';
GO

/*Lệnh Restore (chạy khi kiểm thử phục hồi - lưu ý ngắt các kết nối khác trước khi chạy)
USE master;
GO
ALTER DATABASE QuanLyQuanCaPhe SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE QuanLyQuanCaPhe
FROM DISK = N'/var/opt/mssql/data/QuanLyQuanCaPhe_Full.bak'
WITH NORECOVERY, REPLACE;
RESTORE DATABASE QuanLyQuanCaPhe
FROM DISK = N'/var/opt/mssql/data/QuanLyQuanCaPhe_Diff.bak'
WITH RECOVERY;
ALTER DATABASE QuanLyQuanCaPhe SET MULTI_USER;
GO
*/
