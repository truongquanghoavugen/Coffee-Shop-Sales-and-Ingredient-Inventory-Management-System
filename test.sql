USE QuanLyQuanCaPhe;
GO

-- === 6.1. KIá»‚M THá»¬ RÃ€NG BUá»˜C TOÃ€N Váº¸N ===

-- [TC-DL01] TrÃ¹ng UNIQUE (TenNL) -> Ká»³ vá»ng: BÃ¡o lá»—i Violation of UNIQUE KEY constraint
BEGIN TRY
    INSERT INTO dbo.NGUYENLIEU (TenNL, DonViTinh, TonKho, MucTonToiThieu)
    VALUES (N'Háº¡t cÃ  phÃª', N'g', 100, 50);
END TRY
BEGIN CATCH
    SELECT N'TC-DL01' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
END CATCH;

-- [TC-DL02] Vi pháº¡m khÃ³a ngoáº¡i (MaMon khÃ´ng tá»“n táº¡i) -> Ká»³ vá»ng: BÃ¡o lá»—i FOREIGN KEY constraint
BEGIN TRY
    INSERT INTO dbo.CONGTHUC (MaMon, MaNL, DinhLuong) VALUES (9999, 1, 10);
END TRY
BEGIN CATCH
    SELECT N'TC-DL02' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
END CATCH;

-- [TC-DL03] Vi pháº¡m NOT NULL (Bá» trá»‘ng TenNL) -> Ká»³ vá»ng: BÃ¡o lá»—i Cannot insert the value NULL
BEGIN TRY
    INSERT INTO dbo.NGUYENLIEU (TenNL, DonViTinh) VALUES (NULL, N'g');
END TRY
BEGIN CATCH
    SELECT N'TC-DL03' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
END CATCH;

-- [TC-DL04] Vi pháº¡m CHECK sá»‘ Ã¢m (GiaBan = -15000) -> Ká»³ vá»ng: BÃ¡o lá»—i CK_MON_Gia
BEGIN TRY
    INSERT INTO dbo.MON (TenMon, MaLoai, KichCo, GiaBan) VALUES (N'MÃ³n lá»—i giÃ¡', 1, N'M', -15000);
END TRY
BEGIN CATCH
    SELECT N'TC-DL04' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
END CATCH;

-- [TC-DL05] Vi pháº¡m CHECK tráº¡ng thÃ¡i (TrangThai ngoÃ i táº­p há»£p lá»‡) -> Ká»³ vá»ng: BÃ¡o lá»—i CK_DH_TT
BEGIN TRY
    INSERT INTO dbo.DONHANG (MaNV, HinhThuc, TrangThai) VALUES (1, N'MangDi', N'TrangThaiSai');
END TRY
BEGIN CATCH
    SELECT N'TC-DL05' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
END CATCH;
GO

-- [TC-NV01] ThÃªm mÃ³n má»›i & thiáº¿t láº­p cÃ´ng thá»©c há»£p lá»‡
BEGIN TRAN;
    DECLARE @MaLoaiCF INT = (SELECT TOP 1 MaLoai FROM dbo.LOAIMON WHERE TenLoai = N'CÃ  phÃª');
    INSERT INTO dbo.MON (TenMon, MaLoai, KichCo, GiaBan, TrangThai)
    VALUES (N'Báº¡c xá»‰u', @MaLoaiCF, N'M', 35000, N'DangBan');
    DECLARE @MaMonBX INT = SCOPE_IDENTITY();

    INSERT INTO dbo.CONGTHUC (MaMon, MaNL, DinhLuong)
    SELECT @MaMonBX, MaNL, 15 FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª';
    INSERT INTO dbo.CONGTHUC (MaMon, MaNL, DinhLuong)
    SELECT @MaMonBX, MaNL, 40 FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c';

    SELECT N'TC-NV01' AS MaTC, * FROM dbo.vw_MonVaCongThuc WHERE MaMon = @MaMonBX;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-NV02] BÃ¡n hÃ ng há»£p lá»‡, trá»« kho & thanh toÃ¡n báº±ng ViDienTu
BEGIN TRAN;
    DECLARE @NVTN2 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    DECLARE @Ban2 INT  = (SELECT TOP 1 MaBan FROM dbo.BAN WHERE TenBan = N'BÃ n 01');
    DECLARE @MonCF2 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');
    DECLARE @MonTD2 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'TrÃ  Ä‘Ã o');

    INSERT INTO dbo.DONHANG (MaNV, MaBan, HinhThuc) VALUES (@NVTN2, @Ban2, N'TaiBan');
    DECLARE @MaDon2 INT = SCOPE_IDENTITY();

    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon2, @MonCF2, 1, 30000);
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon2, @MonTD2, 1, 35000);

    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon2;
    EXEC dbo.sp_ThanhToanDon @MaDon = @MaDon2, @PhuongThucTT = N'ViDienTu';

    SELECT N'TC-NV02 - ÄÆ¡n hÃ ng' AS MaTC, MaDon, TongTien, PhuongThucTT, TrangThai, NgayThanhToan
    FROM dbo.DONHANG WHERE MaDon = @MaDon2;

    SELECT N'TC-NV02 - Lá»‹ch sá»­ kho' AS MaTC, MaNL, LoaiBienDong, SoLuongThayDoi, TonSau, LoaiChungTu, MaChungTu
    FROM dbo.LICHSUKHO WHERE LoaiChungTu = N'DONHANG' AND MaChungTu = @MaDon2;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-NV03] Nháº­p kho tá»« nhÃ  cung cáº¥p & xÃ¡c nháº­n tÄƒng tá»“n kho
BEGIN TRAN;
    DECLARE @NCC3 INT   = (SELECT TOP 1 MaNCC FROM dbo.NHACUNGCAP);
    DECLARE @NVKho3 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Kho');
    DECLARE @NLCF3 INT  = (SELECT TOP 1 MaNL FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª');
    DECLARE @TonTruoc3 DECIMAL(12,3) = (SELECT TonKho FROM dbo.NGUYENLIEU WHERE MaNL = @NLCF3);

    INSERT INTO dbo.PHIEUNHAP (MaNCC, MaNV, TrangThai, GhiChu)
    VALUES (@NCC3, @NVKho3, N'ChoXacNhan', N'Test TC-NV03');
    DECLARE @MaPN3 INT = SCOPE_IDENTITY();

    INSERT INTO dbo.CHITIETPHIEUNHAP (MaPN, MaNL, SoLuong, DonGiaNhap)
    VALUES (@MaPN3, @NLCF3, 5000, 150);

    EXEC dbo.sp_XacNhanPhieuNhap @MaPN = @MaPN3;

    SELECT N'TC-NV03' AS MaTC, pn.MaPN, pn.TrangThai, pn.TongTien,
           @TonTruoc3 AS TonTruocNhap, nl.TonKho AS TonSauNhap, ls.LoaiBienDong, ls.SoLuongThayDoi
    FROM dbo.PHIEUNHAP pn
    JOIN dbo.LICHSUKHO ls ON ls.LoaiChungTu = N'PHIEUNHAP' AND ls.MaChungTu = pn.MaPN
    JOIN dbo.NGUYENLIEU nl ON nl.MaNL = ls.MaNL
    WHERE pn.MaPN = @MaPN3;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-NV04] Há»§y Ä‘Æ¡n & hoÃ n kho theo tiáº¿n Ä‘á»™ pha cháº¿ (test cáº£ ChoPhaChe vÃ  DangPhaChe)
-- Pháº§n 4a: Há»§y khi chÆ°a pha cháº¿ (ChoPhaChe) -> tá»± Ä‘á»™ng hoÃ n kho vÃ  ghi HOAN_HUY
BEGIN TRAN;
    DECLARE @NVTN4 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    DECLARE @MonCF4 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');
    DECLARE @TonTruocBan4 DECIMAL(12,3) = (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª');

    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN4, N'MangDi');
    DECLARE @MaDon4a INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon4a, @MonCF4, 2, 30000);
    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon4a;

    -- Há»§y Ä‘Æ¡n khi TrangThaiPhaChe = 'ChoPhaChe'
    EXEC dbo.sp_HuyDon @MaDon = @MaDon4a, @LyDo = N'KhÃ¡ch Ä‘á»•i Ã½ trÆ°á»›c khi pha';

    SELECT N'TC-NV04a (HoÃ n kho)' AS MaTC, d.MaDon, d.TrangThai, d.TrangThaiPhaChe, d.LyDoHuy,
           @TonTruocBan4 AS TonBanDau,
           (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª') AS TonSauHoan
        FROM dbo.DONHANG d
        WHERE d.MaDon = @MaDon4a;

    SELECT N'TC-NV04a - Lá»‹ch sá»­' AS MaTC, MaNL, LoaiBienDong, SoLuongThayDoi, TonSau
    FROM dbo.LICHSUKHO WHERE LoaiChungTu = N'DONHANG' AND MaChungTu = @MaDon4a ORDER BY MaLS;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- Pháº§n 4b: Thá»­ há»§y Ä‘Æ¡n Ä‘ang pha cháº¿ (DangPhaChe) khÃ´ng cÃ³ Quáº£n lÃ½ duyá»‡t -> bá»‹ cháº·n (lá»—i 52032)
DECLARE @NVTN4b INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
DECLARE @MonCF4b INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');
DECLARE @MaDon4b INT;

INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN4b, N'MangDi');
SET @MaDon4b = SCOPE_IDENTITY();
INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon4b, @MonCF4b, 1, 30000);
EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon4b;
EXEC dbo.sp_ThanhToanDon @MaDon = @MaDon4b, @PhuongThucTT = N'TienMat';
EXEC dbo.sp_CapNhatTienDoPhaChe @MaDon = @MaDon4b, @TrangThaiMoi = N'DangPhaChe';

BEGIN TRY
    EXEC dbo.sp_HuyDon @MaDon = @MaDon4b, @LyDo = N'Thá»­ há»§y khÃ´ng cÃ³ Quáº£n lÃ½ duyá»‡t', @MaNVDuyet = @NVTN4b;
END TRY
BEGIN CATCH
    SELECT N'TC-NV04b (Cháº·n há»§y khi Ä‘ang pha)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
END CATCH;

-- Dá»n dáº¹p Ä‘Æ¡n táº¡m TC-NV04b (hoÃ n láº¡i tá»“n kho & xÃ³a váº¿t táº¡m Ä‘á»ƒ giá»¯ sáº¡ch CSDL)
DECLARE @TonCF4b DECIMAL(12,3), @TonSD4b DECIMAL(12,3);
DELETE FROM dbo.LICHSUKHO WHERE LoaiChungTu = N'DONHANG' AND MaChungTu = @MaDon4b;
UPDATE dbo.NGUYENLIEU SET TonKho = TonKho + 18 WHERE TenNL = N'Háº¡t cÃ  phÃª';
UPDATE dbo.NGUYENLIEU SET TonKho = TonKho + 25 WHERE TenNL = N'Sá»¯a Ä‘áº·c';
UPDATE dbo.DONHANG SET TrangThai = N'DangXuLy' WHERE MaDon = @MaDon4b;
DELETE FROM dbo.CHITIETDONHANG WHERE MaDon = @MaDon4b;
DELETE FROM dbo.DONHANG WHERE MaDon = @MaDon4b;
GO

-- [TC-NV05] Kiá»ƒm kÃª & Ä‘iá»u chá»‰nh chÃªnh lá»‡ch tá»“n kho (-100ml Sá»¯a Ä‘áº·c)
BEGIN TRAN;
    DECLARE @NVKho5 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Kho');
    DECLARE @NVQL5  INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Quáº£n lÃ½');
    DECLARE @NLSD5  INT = (SELECT TOP 1 MaNL FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c');
    DECLARE @MaPK5  INT;

    EXEC dbo.sp_TaoPhieuKiemKe @MaNVKiem = @NVKho5, @GhiChu = N'Test kiá»ƒm kÃª TC-NV05', @MaPK = @MaPK5 OUTPUT;
    -- Giáº£ láº­p Ä‘áº¿m thá»±c táº¿ Sá»¯a Ä‘áº·c thiáº¿u 100ml so vá»›i tá»“n há»‡ thá»‘ng
    UPDATE dbo.CHITIETKIEMKE SET TonThucTe = TonHeThong - 100 WHERE MaPK = @MaPK5 AND MaNL = @NLSD5;

    EXEC dbo.sp_DuyetPhieuKiemKe @MaPK = @MaPK5, @MaNVDuyet = @NVQL5;

    SELECT N'TC-NV05' AS MaTC, pk.MaPK, pk.TrangThai, ct.TonHeThong, ct.TonThucTe, ct.ChenhLech,
           nl.TonKho AS TonSauDieuChinh, ls.LoaiBienDong, ls.SoLuongThayDoi
    FROM dbo.PHIEUKIEMKE pk
    JOIN dbo.CHITIETKIEMKE ct ON ct.MaPK = pk.MaPK AND ct.MaNL = @NLSD5
    JOIN dbo.NGUYENLIEU nl ON nl.MaNL = ct.MaNL
    JOIN dbo.LICHSUKHO ls ON ls.LoaiChungTu = N'PHIEUKIEMKE' AND ls.MaChungTu = pk.MaPK AND ls.MaNL = @NLSD5
    WHERE pk.MaPK = @MaPK5;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-NV06] Cháº·n bÃ¡n mÃ³n chÆ°a cÃ³ cÃ´ng thá»©c (Trigger trg_CTDH_KiemTra cháº·n ngay khi INSERT)
BEGIN TRAN;
    DECLARE @MaLoaiTra INT = (SELECT TOP 1 MaLoai FROM dbo.LOAIMON WHERE TenLoai = N'TrÃ ');
    INSERT INTO dbo.MON (TenMon, MaLoai, KichCo, GiaBan, TrangThai)
    VALUES (N'TrÃ  chanh chÆ°a cÃ´ng thá»©c', @MaLoaiTra, N'M', 25000, N'DangBan');
    DECLARE @MaMonNoCT INT = SCOPE_IDENTITY();

    DECLARE @NVTN6 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN6, N'MangDi');
    DECLARE @MaDonTest6 INT = SCOPE_IDENTITY();

    BEGIN TRY
        INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia)
        VALUES (@MaDonTest6, @MaMonNoCT, 1, 25000);
    END TRY
    BEGIN CATCH
        SELECT N'TC-NV06' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-NV07] Cháº·n bÃ¡n mÃ³n ngá»«ng kinh doanh (MON.TrangThai = 'NgungBan')
BEGIN TRAN;
    DECLARE @MaLoaiCF7 INT = (SELECT TOP 1 MaLoai FROM dbo.LOAIMON WHERE TenLoai = N'CÃ  phÃª');
    INSERT INTO dbo.MON (TenMon, MaLoai, KichCo, GiaBan, TrangThai)
    VALUES (N'CÃ  phÃª trá»©ng ngá»«ng bÃ¡n', @MaLoaiCF7, N'M', 45000, N'NgungBan');
    DECLARE @MaMonStop INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CONGTHUC (MaMon, MaNL, DinhLuong)
    SELECT @MaMonStop, MaNL, 15 FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª';

    DECLARE @NVTN7 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN7, N'MangDi');
    DECLARE @MaDonTest7 INT = SCOPE_IDENTITY();

    BEGIN TRY
        INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia)
        VALUES (@MaDonTest7, @MaMonStop, 1, 45000);
    END TRY
    BEGIN CATCH
        SELECT N'TC-NV07' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

--6.3. KIá»‚M THá»¬ KIá»‚M SOÃT Tá»’N KHO (7 TEST CASES: TC-TK01 -> TC-TK07)

-- [TC-TK01] ÄÆ¡n hÃ ng Ä‘á»§ nguyÃªn liá»‡u cho toÃ n bá»™ mÃ³n -> trá»« kho Ä‘Ãºng Ä‘á»‹nh má»©c
BEGIN TRAN;
    DECLARE @NVTN_TK1 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    DECLARE @MonCF_TK1 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');
    DECLARE @MonTD_TK1 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'TrÃ  Ä‘Ã o');

    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN_TK1, N'MangDi');
    DECLARE @MaDon_TK1 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon_TK1, @MonCF_TK1, 2, 30000);
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon_TK1, @MonTD_TK1, 1, 35000);

    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon_TK1;

    SELECT N'TC-TK01' AS MaTC, nl.TenNL, ls.LoaiBienDong, ls.SoLuongThayDoi, ls.TonSau, nl.TonKho AS TonHienTai
    FROM dbo.LICHSUKHO ls
    JOIN dbo.NGUYENLIEU nl ON nl.MaNL = ls.MaNL
    WHERE ls.LoaiChungTu = N'DONHANG' AND ls.MaChungTu = @MaDon_TK1;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-TK02] ÄÆ¡n hÃ ng gá»“m 2 mÃ³n nhÆ°ng mÃ³n thá»© 2 thiáº¿u nguyÃªn liá»‡u -> ROLLBACK toÃ n bá»™, mÃ³n 1 khÃ´ng bá»‹ trá»« nháº§m
DECLARE @TonTraCu2 DECIMAL(12,3) = (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'TrÃ  Ä‘en');
DECLARE @TonCFCu2  DECIMAL(12,3) = (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª');
DECLARE @NVTN_TK2 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
DECLARE @MonCF_TK2 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');
DECLARE @MonTD_TK2 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'TrÃ  Ä‘Ã o');

-- Giáº£ láº­p TrÃ  Ä‘en chá»‰ cÃ²n 5g (khÃ´ng Ä‘á»§ cho 1 TrÃ  Ä‘Ã o cáº§n 10g), trong khi CÃ  phÃª váº«n ráº¥t dÆ°
UPDATE dbo.NGUYENLIEU SET TonKho = 5 WHERE TenNL = N'TrÃ  Ä‘en';

INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN_TK2, N'MangDi');
DECLARE @MaDon_TK2 INT = SCOPE_IDENTITY();
INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon_TK2, @MonCF_TK2, 1, 30000);
INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon_TK2, @MonTD_TK2, 1, 35000);

BEGIN TRY
    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon_TK2;
END TRY
BEGIN CATCH
    SELECT N'TC-TK02' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS ThongBaoTuChoi,
           @TonCFCu2 AS TonCaPheTruoc,
           (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Háº¡t cÃ  phÃª') AS TonCaPheSauRollback,
           (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'TrÃ  Ä‘en') AS TonTraDenGiuNguyen;
END CATCH;

-- HoÃ n tráº£ dá»¯ liá»‡u gá»‘c sau khi chá»¥p áº£nh TC-TK02
DELETE FROM dbo.CHITIETDONHANG WHERE MaDon = @MaDon_TK2;
DELETE FROM dbo.DONHANG WHERE MaDon = @MaDon_TK2;
UPDATE dbo.NGUYENLIEU SET TonKho = @TonTraCu2 WHERE TenNL = N'TrÃ  Ä‘en';
GO

-- [TC-TK03] Nhiá»u mÃ³n dÃ¹ng chung nguyÃªn liá»‡u (Sá»¯a Ä‘áº·c) cá»™ng gá»™p vÆ°á»£t tá»“n kho -> ROLLBACK & giá»¯ nguyÃªn 90ml
DECLARE @TonSDCu3 DECIMAL(12,3) = (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c');
DECLARE @MaLoai3  INT = (SELECT TOP 1 MaLoai FROM dbo.LOAIMON WHERE TenLoai = N'CÃ  phÃª');
DECLARE @NVTN3    INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');

UPDATE dbo.NGUYENLIEU SET TonKho = 90 WHERE TenNL = N'Sá»¯a Ä‘áº·c';

INSERT INTO dbo.MON (TenMon, MaLoai, KichCo, GiaBan, TrangThai) VALUES (N'Báº¡c xá»‰u test TK03', @MaLoai3, N'M', 35000, N'DangBan');
DECLARE @MaBX3 INT = SCOPE_IDENTITY();
INSERT INTO dbo.CONGTHUC (MaMon, MaNL, DinhLuong) SELECT @MaBX3, MaNL, 40 FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c';

DECLARE @MaCFS3 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');
INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN3, N'MangDi');
DECLARE @MaDon3 INT = SCOPE_IDENTITY();
-- 2 CÃ  phÃª sá»¯a (2 * 25ml = 50ml) + 2 Báº¡c xá»‰u (2 * 40ml = 80ml) => Tá»•ng cáº§n 130ml > 90ml
INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon3, @MaCFS3, 2, 30000);
INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon3, @MaBX3,  2, 35000);

BEGIN TRY
    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon3;
END TRY
BEGIN CATCH
    SELECT N'TC-TK03' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS ThongBaoTuChoi,
           (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c') AS TonSuaDacGiuNguyen;
END CATCH;

-- HoÃ n tráº£ dá»¯ liá»‡u gá»‘c sau khi chá»¥p áº£nh TC-TK03
DELETE FROM dbo.CHITIETDONHANG WHERE MaDon = @MaDon3;
DELETE FROM dbo.DONHANG WHERE MaDon = @MaDon3;
DELETE FROM dbo.CONGTHUC WHERE MaMon = @MaBX3;
DELETE FROM dbo.MON WHERE MaMon = @MaBX3;
UPDATE dbo.NGUYENLIEU SET TonKho = @TonSDCu3 WHERE TenNL = N'Sá»¯a Ä‘áº·c';
GO

-- [TC-TK04] Tá»“n kho Ä‘Ãºng báº±ng Ä‘á»‹nh lÆ°á»£ng cáº§n dÃ¹ng -> trá»« vá» Ä‘Ãºng 0
BEGIN TRAN;
    UPDATE dbo.NGUYENLIEU SET TonKho = 10 WHERE TenNL = N'TrÃ  Ä‘en';
    DECLARE @NVTN4 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    DECLARE @MaTraDao4 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'TrÃ  Ä‘Ã o');

    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN4, N'MangDi');
    DECLARE @MaDon4 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@MaDon4, @MaTraDao4, 1, 35000);

    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @MaDon4;
    SELECT N'TC-TK04' AS MaTC, TenNL, TonKho AS TonKhoSauKhiBan FROM dbo.NGUYENLIEU WHERE TenNL = N'TrÃ  Ä‘en';
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

/* ----------------------------------------------------------------------------
   [TC-TK05] HAI THU NGÃ‚N Äá»’NG THá»œI Táº O ÄÆ N TRÃ™NG NGUYÃŠN LIá»†U Sáº®P Háº¾T
   (Cháº¡y trÃªn 2 tab Query Console song song trong DataGrip Ä‘á»ƒ tháº¥y rÃµ khÃ³a UPDLOCK)
   ----------------------------------------------------------------------------
   --- BÆ¯á»šC 1: Cháº¡y Ä‘oáº¡n chuáº©n bá»‹ nÃ y trÆ°á»›c ---
   USE QuanLyQuanCaPhe;
   UPDATE dbo.NGUYENLIEU SET TonKho = 25 WHERE TenNL = N'Sá»¯a Ä‘áº·c'; -- Chá»‰ Ä‘á»§ Ä‘Ãºng 1 ly CÃ  phÃª sá»¯a
   INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (3, N'MangDi'); -- Giáº£ sá»­ sinh MaDon = A
   INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (SCOPE_IDENTITY(), 1, 1, 30000);
   INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (3, N'MangDi'); -- Giáº£ sá»­ sinh MaDon = B
   INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (SCOPE_IDENTITY(), 1, 1, 30000);
   SELECT TOP 2 MaDon FROM dbo.DONHANG ORDER BY MaDon DESC; -- Xem 2 mÃ£ Ä‘Æ¡n A vÃ  B vá»«a táº¡o

   --- BÆ¯á»šC 2 (Console 1 - Thu ngÃ¢n 1): KhÃ³a dÃ²ng Sá»¯a Ä‘áº·c, giá»¯ 10 giÃ¢y rá»“i má»›i trá»« kho ---
   BEGIN TRAN;
       SELECT MaNL, TonKho FROM dbo.NGUYENLIEU WITH (UPDLOCK, HOLDLOCK) WHERE TenNL = N'Sá»¯a Ä‘áº·c';
       WAITFOR DELAY '00:00:10'; -- Trong 10 giÃ¢y nÃ y, sang Console 2 báº¥m cháº¡y ngay!
       EXEC dbo.sp_XacNhanDonTruKho @MaDon = <MaDon_A>;
   COMMIT TRAN;
   SELECT N'TC-TK05 (Console 1 - ThÃ nh cÃ´ng)' AS MaTC, TenNL, TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c';

   --- BÆ¯á»šC 3 (Console 2 - Thu ngÃ¢n 2): Cháº¡y ngay trong lÃºc Console 1 Ä‘ang delay 10s ---
   BEGIN TRY
       EXEC dbo.sp_XacNhanDonTruKho @MaDon = <MaDon_B>;
   END TRY
   BEGIN CATCH
       SELECT N'TC-TK05 (Console 2 - Chá» khÃ³a rá»“i ROLLBACK)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
   END CATCH;

   --- BÆ¯á»šC 4 (Dá»n dáº¹p sau khi chá»¥p áº£nh TC-TK05): KhÃ´i phá»¥c láº¡i tá»“n kho Sá»¯a Ä‘áº·c vá» 2950 ---
   UPDATE dbo.NGUYENLIEU SET TonKho = 2950 WHERE TenNL = N'Sá»¯a Ä‘áº·c';
   ---------------------------------------------------------------------------- */

-- [TC-TK06] Há»§y Ä‘Æ¡n A hoÃ n kho nguyÃªn liá»‡u cuá»‘i cÃ¹ng, sau Ä‘Ã³ táº¡o & bÃ¡n thÃ nh cÃ´ng ÄÆ¡n B
BEGIN TRAN;
    UPDATE dbo.NGUYENLIEU SET TonKho = 10 WHERE TenNL = N'TrÃ  Ä‘en';
    DECLARE @NVTN6 INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');
    DECLARE @MonTD6 INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'TrÃ  Ä‘Ã o');

    -- ÄÆ¡n A mua háº¿t 10g TrÃ  Ä‘en cuá»‘i cÃ¹ng -> tá»“n vá» 0
    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN6, N'MangDi');
    DECLARE @DonA INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@DonA, @MonTD6, 1, 35000);
    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @DonA;

    -- Há»§y ÄÆ¡n A khi chÆ°a pha cháº¿ -> hoÃ n tráº£ 10g TrÃ  Ä‘en vÃ o kho
    EXEC dbo.sp_HuyDon @MaDon = @DonA, @LyDo = N'KhÃ¡ch há»§y Ä‘Æ¡n A';
    DECLARE @TonSauHuyA DECIMAL(12,3) = (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'TrÃ  Ä‘en');

    -- Táº¡o ÄÆ¡n B bÃ¡n láº¡i Ä‘Ãºng 10g TrÃ  Ä‘en vá»«a Ä‘Æ°á»£c hoÃ n
    INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN6, N'MangDi');
    DECLARE @DonB INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@DonB, @MonTD6, 1, 35000);
    EXEC dbo.sp_XacNhanDonTruKho @MaDon = @DonB;

    SELECT N'TC-TK06' AS MaTC, @DonA AS MaDonA_DaHuy, @TonSauHuyA AS TonSauHoanKhoA,
           @DonB AS MaDonB_BanThanhCong,
           (SELECT TonKho FROM dbo.NGUYENLIEU WHERE TenNL = N'TrÃ  Ä‘en') AS TonSauBanB;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-TK07] Cáº£nh bÃ¡o nguyÃªn liá»‡u cháº¡m hoáº·c xuá»‘ng dÆ°á»›i má»©c tá»“n tá»‘i thiá»ƒu (vw_CanhBaoTonKho)
BEGIN TRAN;
    -- Giáº£ láº­p TrÃ  Ä‘en giáº£m vá» 50g (<= MucTonToiThieu 100g) vÃ  Sá»¯a Ä‘áº·c vá» 0ml
    UPDATE dbo.NGUYENLIEU SET TonKho = 50 WHERE TenNL = N'TrÃ  Ä‘en';
    UPDATE dbo.NGUYENLIEU SET TonKho = 0  WHERE TenNL = N'Sá»¯a Ä‘áº·c';

    SELECT N'TC-TK07' AS MaTC, * FROM dbo.vw_CanhBaoTonKho ORDER BY TonKho;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO
-- ============================================================================
-- 6.4. KIá»‚M THá»¬ PHÃ‚N QUYá»€N Báº¢O Máº¬T (5 TEST CASES: TC-PQ01 -> TC-PQ05)
-- ============================================================================

-- [TC-PQ01] Admin (sa / db_owner): Táº¡o tÃ i khoáº£n trong NGUOIDUNG & gÃ¡n vai trÃ² thÃ nh cÃ´ng
BEGIN TRAN;
    INSERT INTO dbo.NHANVIEN (HoTen, SoDienThoai, ChucVu, NgayVaoLam)
    VALUES (N'NhÃ¢n viÃªn test Admin', N'0999888777', N'Thu ngÃ¢n', '2026-11-23');
    DECLARE @NVTest INT = SCOPE_IDENTITY();

    INSERT INTO dbo.NGUOIDUNG (MaNV, TenDangNhap, MatKhauHash, TrangThai)
    VALUES (@NVTest, N'test.admin.create', N'HASH_DEMO_TEST', N'HoatDong');
    DECLARE @NDTest INT = SCOPE_IDENTITY();

    INSERT INTO dbo.NGUOIDUNG_VAITRO (MaND, MaVaiTro)
    SELECT @NDTest, MaVaiTro FROM dbo.VAITRO WHERE TenVaiTro = N'ThuNgan';

    SELECT N'TC-PQ01 (Admin táº¡o TK thÃ nh cÃ´ng)' AS MaTC, nd.TenDangNhap, vt.TenVaiTro, nd.TrangThai
    FROM dbo.NGUOIDUNG nd
    JOIN dbo.NGUOIDUNG_VAITRO nv ON nv.MaND = nd.MaND
    JOIN dbo.VAITRO vt ON vt.MaVaiTro = nv.MaVaiTro
    WHERE nd.MaND = @NDTest;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-PQ02] QuanLy: Sá»­a giÃ¡ bÃ¡n MON, thÃªm cÃ´ng thá»©c & xem View doanh thu vw_DoanhThuTheoNgay thÃ nh cÃ´ng
BEGIN TRAN;
    EXECUTE AS USER = 'user_quanly';
        -- 1. Sá»­a giÃ¡ bÃ¡n
        UPDATE dbo.MON SET GiaBan = 32000 WHERE TenMon = N'CÃ  phÃª sá»¯a' AND KichCo = N'M';
        SELECT N'TC-PQ02a (QuanLy sá»­a giÃ¡ thÃ nh cÃ´ng)' AS MaTC, TenMon, KichCo, GiaBan
        FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a' AND KichCo = N'M';

        -- 2. ThÃªm Ä‘á»‹nh má»©c vÃ o CONGTHUC (thÃªm TrÃ  Ä‘en vÃ o TrÃ  Ä‘Ã o hoáº·c Ä‘á»‹nh má»©c phá»¥)
        DECLARE @MaMonTD INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'TrÃ  Ä‘Ã o');
        DECLARE @MaNLSD  INT = (SELECT TOP 1 MaNL FROM dbo.NGUYENLIEU WHERE TenNL = N'Sá»¯a Ä‘áº·c');
        INSERT INTO dbo.CONGTHUC (MaMon, MaNL, DinhLuong) VALUES (@MaMonTD, @MaNLSD, 10.000);
        SELECT N'TC-PQ02b (QuanLy thÃªm cÃ´ng thá»©c)' AS MaTC, TenMon, TenNL, DinhLuong
        FROM dbo.vw_MonVaCongThuc WHERE MaMon = @MaMonTD AND MaNL = @MaNLSD;

        -- 3. Xem View doanh thu
        SELECT N'TC-PQ02c (QuanLy xem doanh thu)' AS MaTC, * FROM dbo.vw_DoanhThuTheoNgay;
    REVERT;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-PQ03] ThuNgan: Táº¡o Ä‘Æ¡n & thanh toÃ¡n thÃ nh cÃ´ng; thá»­ sá»­a MON.GiaBan vÃ  NGUYENLIEU.TonKho bá»‹ tá»« chá»‘i (lá»—i 229)
BEGIN TRAN;
    -- Láº¥y ID trÆ°á»›c khi Ä‘á»•i sang quyá»n user_thungan (vÃ¬ ThuNgan khÃ´ng cÃ³ quyá»n xem báº£ng NHANVIEN)
    DECLARE @NVTN INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Thu ngÃ¢n');

    EXECUTE AS USER = 'user_thungan';
        DECLARE @MonCF INT = (SELECT TOP 1 MaMon FROM dbo.MON WHERE TenMon = N'CÃ  phÃª sá»¯a');

        -- Thao tÃ¡c há»£p lá»‡: táº¡o Ä‘Æ¡n, trá»« kho vÃ  thanh toÃ¡n
        INSERT INTO dbo.DONHANG (MaNV, HinhThuc) VALUES (@NVTN, N'MangDi');
        DECLARE @DonPQ3 INT = SCOPE_IDENTITY();
        INSERT INTO dbo.CHITIETDONHANG (MaDon, MaMon, SoLuong, DonGia) VALUES (@DonPQ3, @MonCF, 1, 30000);
        EXEC dbo.sp_XacNhanDonTruKho @MaDon = @DonPQ3;
        EXEC dbo.sp_ThanhToanDon @MaDon = @DonPQ3, @PhuongThucTT = N'TienMat';

        SELECT N'TC-PQ03a (ThuNgan bÃ¡n hÃ ng thÃ nh cÃ´ng)' AS MaTC, MaDon, TongTien, TrangThai
        FROM dbo.DONHANG WHERE MaDon = @DonPQ3;

        -- Thao tÃ¡c trÃ¡i phÃ©p 1: sá»­a giÃ¡ bÃ¡n
        BEGIN TRY
            EXEC(N'UPDATE dbo.MON SET GiaBan = 1000 WHERE TenMon = N''CÃ  phÃª sá»¯a'';');
        END TRY
        BEGIN CATCH
            SELECT N'TC-PQ03b (ThuNgan sá»­a giÃ¡ bá»‹ cháº·n)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
        END CATCH;

        -- Thao tÃ¡c trÃ¡i phÃ©p 2: sá»­a tá»“n kho trá»±c tiáº¿p
        BEGIN TRY
            EXEC(N'UPDATE dbo.NGUYENLIEU SET TonKho = 99999 WHERE TenNL = N''Sá»¯a Ä‘áº·c'';');
        END TRY
        BEGIN CATCH
            SELECT N'TC-PQ03c (ThuNgan sá»­a kho bá»‹ cháº·n)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
        END CATCH;
    REVERT;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-PQ04] PhaChe: Xem Ä‘Æ¡n & cÃ´ng thá»©c, cáº­p nháº­t tiáº¿n Ä‘á»™ pha cháº¿ thÃ nh cÃ´ng; thá»­ xem PHIEUNHAP bá»‹ tá»« chá»‘i (lá»—i 229)
BEGIN TRAN;
    EXECUTE AS USER = 'user_phache';
        -- Thao tÃ¡c há»£p lá»‡ 1: xem cÃ´ng thá»©c
        SELECT TOP 3 N'TC-PQ04a (PhaChe xem cÃ´ng thá»©c)' AS MaTC, TenMon, TenNL, DinhLuong, DonViTinh
        FROM dbo.vw_MonVaCongThuc;

        -- Thao tÃ¡c há»£p lá»‡ 2: cáº­p nháº­t tiáº¿n Ä‘á»™ pha cháº¿ Ä‘Æ¡n Ä‘Ã£ thanh toÃ¡n
        DECLARE @DonDaTT INT = (SELECT TOP 1 MaDon FROM dbo.DONHANG WHERE TrangThai = N'DaThanhToan');
        EXEC dbo.sp_CapNhatTienDoPhaChe @MaDon = @DonDaTT, @TrangThaiMoi = N'DangPhaChe';
        SELECT N'TC-PQ04b (PhaChe cáº­p nháº­t tiáº¿n Ä‘á»™)' AS MaTC, MaDon, TrangThaiPhaChe
        FROM dbo.DONHANG WHERE MaDon = @DonDaTT;

        -- Thao tÃ¡c trÃ¡i phÃ©p: xem báº£ng PHIEUNHAP
        BEGIN TRY
            EXEC(N'SELECT * FROM dbo.PHIEUNHAP;');
        END TRY
        BEGIN CATCH
            SELECT N'TC-PQ04c (PhaChe xem phiáº¿u nháº­p bá»‹ cháº·n)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
        END CATCH;
    REVERT;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO

-- [TC-PQ05] Kho: Xem tá»“n kho & láº­p phiáº¿u nháº­p thÃ nh cÃ´ng; thá»­ xÃ³a DONHANG vÃ  xem vw_DoanhThuTheoNgay bá»‹ tá»« chá»‘i (lá»—i 229)
BEGIN TRAN;
    -- Láº¥y ID trÆ°á»›c khi Ä‘á»•i sang quyá»n user_kho
    DECLARE @NVKho INT = (SELECT TOP 1 MaNV FROM dbo.NHANVIEN WHERE ChucVu = N'Kho');

    EXECUTE AS USER = 'user_kho';
        -- Thao tÃ¡c há»£p lá»‡ 1: xem cáº£nh bÃ¡o tá»“n kho
        SELECT N'TC-PQ05a (Kho xem tá»“n kho)' AS MaTC, TenNL, TonKho, MucCanhBao FROM dbo.vw_CanhBaoTonKho;

        -- Thao tÃ¡c há»£p lá»‡ 2: láº­p phiáº¿u nháº­p má»›i
        DECLARE @MaNCC INT = (SELECT TOP 1 MaNCC FROM dbo.NHACUNGCAP);

        INSERT INTO dbo.PHIEUNHAP (MaNCC, MaNV, TrangThai, GhiChu) VALUES (@MaNCC, @NVKho, N'ChoXacNhan', N'Test quyá»n Kho');
        SELECT N'TC-PQ05b (Kho láº­p phiáº¿u nháº­p)' AS MaTC, MaPN, TrangThai, GhiChu
        FROM dbo.PHIEUNHAP WHERE MaPN = SCOPE_IDENTITY();

        -- Thao tÃ¡c trÃ¡i phÃ©p 1: xÃ³a Ä‘Æ¡n hÃ ng
        BEGIN TRY
            EXEC(N'DELETE FROM dbo.DONHANG WHERE MaDon = 1;');
        END TRY
        BEGIN CATCH
            SELECT N'TC-PQ05c (Kho xÃ³a Ä‘Æ¡n bá»‹ cháº·n)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
        END CATCH;

        -- Thao tÃ¡c trÃ¡i phÃ©p 2: xem bÃ¡o cÃ¡o doanh thu
        BEGIN TRY
            EXEC(N'SELECT * FROM dbo.vw_DoanhThuTheoNgay;');
        END TRY
        BEGIN CATCH
            SELECT N'TC-PQ05d (Kho xem doanh thu bá»‹ cháº·n)' AS MaTC, ERROR_NUMBER() AS MaLoi, ERROR_MESSAGE() AS KetQuaThucTe;
        END CATCH;
    REVERT;
IF @@TRANCOUNT > 0 ROLLBACK TRAN;
GO
