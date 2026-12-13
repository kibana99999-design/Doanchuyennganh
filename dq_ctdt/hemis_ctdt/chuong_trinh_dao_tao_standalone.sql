-- HEMIS Data Warehouse - Standalone database export: Chuong trinh dao tao

-- PostgreSQL. Run against an empty database: psql -d <database> -f chuong_trinh_dao_tao_standalone.sql

-- Includes required shared lookup tables/data and this module's tables, CRUD functions, and views.

-- Soft delete columns and UpdatedAt trigger are included for the module operations.



BEGIN;



-- ============================================================================

-- Required lookup tables and seed data

-- ============================================================================



-- =============================================
-- Bảng: DM_NganhDaoTao (Danh mục Ngành đào tạo)
-- Mô tả: Lưu trữ danh mục ngành đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_NganhDaoTao (
    Ma VARCHAR(20) PRIMARY KEY,
    TenNganh VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_NganhDaoTao (Ma, TenNganh) VALUES 
('51140201', 'Giáo dục mầm non'),
('51140202', 'Giáo dục tiểu học'),
('51140217', 'Sư phạm Ngữ văn'),
('51140231', 'Sư phạm Tiếng Anh'),
('6140201', 'Giáo dục Mầm non'),
('6140202', 'Giáo dục Tiểu học'),
('6140203', 'Giáo dục Đặc biệt'),
('6140204', 'GDCD'),
('6140206', 'Giáo dục Thể chất'),
('6140207', 'Huấn luyện thể thao'),
('6140208', 'Giáo dục Quốc phòng - An ninh'),
('6140209', 'Sư phạm Toán học'),
('6140210', 'Sư phạm Tin học'),
('6140211', 'Sư phạm Vật lý'),
('6140212', 'Sư phạm Hóa học'),
('6140213', 'Sư phạm Sinh học'),
('6140214', 'Sư phạm kĩ thuật công nghiệp'),
('6140215', 'Sư phạm Kỹ thuật nông nghiệp'),
('6140216', 'Sư phạm Kinh tế gia đình'),
('6140217', 'Sư phạm Ngữ văn'),
('6140218', 'Sư phạm Lịch sử'),
('6140219', 'Sư phạm Địa lý'),
('6140220', 'Sư phạm Công tác Đội thiếu niên Tiền phong HCM'),
('6140221', 'Sư phạm Âm nhạc'),
('6140222', 'Sư phạm Mỹ thuật'),
('6140223', 'Sư phạm Tiếng Bahna'),
('6140224', 'Sư phạm Tiếng Êđê'),
('6140226', 'Sư phạm Tiếng Khmer'),
('6140229', 'Sư phạm Tiếng M`nông'),
('6140230', 'Sư phạm Tiếng Xê đăng'),
('6140231', 'Sư phạm Tiếng Anh'),
('7140101', 'Giáo dục học'),
('7140102', 'Khoa học giáo dục'),
('7140103', 'Công nghệ giáo dục'),
('7140114', 'Quản lý giáo dục'),
('7140115', 'Công nghệ giáo dục'),
('7140116', 'Quản trị công nghệ giáo dục'),
('7140117', 'Quản trị trường học'),
('7140201', 'Giáo dục Mầm non'),
('7140202', 'Giáo dục Tiểu học'),
('7140203', 'Giáo dục Đặc biệt'),
('7140204', 'Giáo dục Công dân'),
('7140205', 'Giáo dục Chính trị'),
('7140206', 'Giáo dục Thể chất'),
('7140207', 'Huấn luyện thể thao'),
('7140208', 'Giáo dục Quốc phòng - An ninh'),
('7140209', 'Sư phạm Toán học'),
('7140210', 'Sư phạm Tin học'),
('7140211', 'Sư phạm Vật lý'),
('7140212', 'Sư phạm Hoá học'),
('7140213', 'Sư phạm Sinh học'),
('7140214', 'Sư phạm Kỹ thuật công nghiệp'),
('7140215', 'Sư phạm Kỹ thuật nông nghiệp'),
('7140217', 'Sư phạm Ngữ văn'),
('7140218', 'Sư phạm Lịch sử'),
('7140219', 'Sư phạm Địa lý'),
('7140221', 'Sư phạm Âm nhạc'),
('7140222', 'Sư phạm Mỹ thuật'),
('7140223', 'Sư phạm Tiếng Bana'),
('7140224', 'Sư phạm Tiếng Êđê'),
('7140225', 'Sư phạm Tiếng Jrai'),
('7140226', 'Sư phạm Tiếng Khmer'),
('7140227', 'Sư phạm Tiếng H`mong'),
('7140228', 'Sư phạm Tiếng Chăm'),
('7140229', 'Sư phạm Tiếng M`nông'),
('7140230', 'Sư phạm Tiếng Xê đăng'),
('7140231', 'Sư phạm Tiếng Anh'),
('7140232', 'Sư phạm Tiếng Nga'),
('7140233', 'Sư phạm Tiếng Pháp'),
('7140234', 'Sư phạm Tiếng Trung Quốc'),
('7140235', 'Sư phạm Tiếng Đức'),
('7140236', 'Sư phạm Tiếng Nhật'),
('7140237', 'Sư phạm Tiếng Hàn Quốc'),
('7140245', 'Sư phạm nghệ thuật'),
('7140246', 'Sư phạm công nghệ'),
('7140247', 'Sư phạm khoa học tự nhiên'),
('7140248', 'Giáo dục pháp luật'),
('7140249', 'Sư phạm Lịch sử - Địa lí'),
('7140250', 'Sư phạm Tin học và Công nghệ tiểu học'),
('7149001', 'Kinh tế giáo dục'),
('7149002', 'Quản trị nhà trường'),
('72101a1', 'Nghệ thuật thị giác'),
('7210101', 'Lý luận, lịch sử và phê bình mỹ thuật'),
('7210103', 'Hội hoạ'),
('7210104', 'Đồ hoạ'),
('7210105', 'Điêu khắc'),
('7210107', 'Gốm'),
('7210110', 'Mỹ thuật đô thị'),
('7210201', 'Âm nhạc học'),
('7210203', 'Sáng tác âm nhạc'),
('7210204', 'Chỉ huy âm nhạc'),
('7210205', 'Thanh nhạc'),
('7210206', 'Quản lý nghệ thuật'),
('7210207', 'Biểu diễn nhạc cụ phương tây'),
('7210208', 'Piano'),
('7210209', 'Nhạc Jazz'),
('7210210', 'Biểu diễn nhạc cụ truyền thống'),
('7210212', 'Công nghệ âm nhạc'),
('7210213', 'Nghệ thuật học'),
('7210215', 'Quản lý âm nhạc'),
('7210221', 'Lý luận, lịch sử và phê bình sân khấu'),
('7210225', 'Biên kịch sân khấu'),
('7210226', 'Diễn viên sân khấu kịch hát'),
('7210227', 'Đạo diễn sân khấu'),
('7210231', 'Lý luận, lịch sử và phê bình điện ảnh, truyền hình'),
('7210233', 'Biên kịch điện ảnh, truyền hình'),
('7210234', 'Diễn viên kịch, điện ảnh - truyền hình'),
('7210235', 'Đạo diễn điện ảnh, truyền hình'),
('7210236', 'Quay phim'),
('7210241', 'Lý luận, lịch sử và phê bình múa'),
('7210242', 'Diễn viên múa'),
('7210243', 'Biên đạo múa'),
('7210244', 'Huấn luyện múa'),
('7210301', 'Nhiếp ảnh'),
('7210302', 'Công nghệ điện ảnh, truyền hình'),
('7210303', 'Thiết kế âm thanh, ánh sáng'),
('7210304', 'Phim'),
('7210402', 'Thiết kế công nghiệp'),
('7210403', 'Thiết kế đồ họa'),
('7210404', 'Thiết kế thời trang'),
('7210405', 'Âm nhạc'),
('7210406', 'Thiết kế mỹ thuật sân khấu, điện ảnh'),
('7210407', 'Thiết kế kỹ thuật số'),
('7210408', 'Nghệ thuật số'),
('7210409', 'Thiết kế Mỹ thuật số'),
('7210412', 'Phục chế mỹ thuật'),
('7210413', 'Giám tuyển mỹ thuật'),
('7220101', 'Tiếng Việt và văn hoá Việt Nam'),
('7220104', 'Hán Nôm'),
('7220105', 'Ngôn ngữ Jrai'),
('7220106', 'Ngôn ngữ Khmer'),
('7220107', 'Ngôn ngữ H`mong'),
('7220108', 'Ngôn ngữ Chăm'),
('7220110', 'Sáng tác văn học'),
('7220112', 'Văn hoá các dân tộc thiểu số Việt Nam'),
('7220113', 'Ngôn ngữ và văn hóa các dân tộc thiểu số Việt Nam'),
('7220201', 'Ngôn ngữ Anh'),
('7220202', 'Ngôn ngữ Nga'),
('7220203', 'Ngôn ngữ Pháp'),
('7220204', 'Ngôn ngữ Trung Quốc'),
('7220205', 'Ngôn ngữ Đức'),
('7220206', 'Ngôn ngữ Tây Ban Nha'),
('7220207', 'Ngôn ngữ Bồ Đào Nha'),
('7220208', 'Ngôn ngữ Italia'),
('7220209', 'Ngôn ngữ Nhật'),
('7220210', 'Ngôn ngữ Hàn Quốc'),
('7220211', 'Ngôn ngữ Ảrập'),
('7220212QTD', 'Văn hóa và truyền thông xuyên quốc gia'),
('7220214', 'Ngôn ngữ Thái Lan'),
('72290a1', 'Điện ảnh và Nghệ thuật đại chúng'),
('7229001', 'Triết học'),
('7229008', 'Chủ nghĩa xã hội khoa học'),
('7229009', 'Tôn giáo học'),
('7229010', 'Lịch sử'),
('7229020', 'Ngôn ngữ học'),
('7229030', 'Văn học'),
('7229040', 'Văn hoá học'),
('7229042', 'Quản lý văn hoá'),
('7229045', 'Gia đình học'),
('7229047', 'Di sản học'),
('7310101', 'Kinh tế'),
('7310102', 'Kinh tế chính trị'),
('7310104', 'Kinh tế đầu tư'),
('7310105', 'Kinh tế phát triển'),
('7310106', 'Kinh tế quốc tế'),
('7310107', 'Thống kê kinh tế'),
('7310108', 'Toán kinh tế'),
('7310109', 'Kinh tế số'),
('7310110', 'Quản lý kinh tế'),
('7310111', 'Nghiên cứu phát triển'),
('7310112', 'Kinh tế tài chính'),
('7310113', 'Kinh tế thể thao'),
('7310201', 'Chính trị học'),
('7310201-01', 'Chính sách công'),
('7310202', 'Xây dựng Đảng và chính quyền nhà nước'),
('7310202-01', 'Chính sách công'),
('7310205', 'Quản lý nhà nước'),
('7310205HCM', 'Quản lý nhà nước'),
('7310205QN', 'Quản lý nhà nước'),
('7310205-01', 'Quản lý nhà nước về kinh tế'),
('7310205-02', 'Quản lý tài chính công'),
('7310206', 'Quan hệ quốc tế'),
('7310301', 'Xã hội học'),
('7310302', 'Nhân học'),
('7310399', 'Giới và phát triển'),
('7310401', 'Tâm lý học'),
('7310402', 'Tham vấn học đường'),
('7310403', 'Tâm lý học giáo dục'),
('7310501', 'Địa lý học'),
('73106a1', 'Kinh doanh thương mại Hàn Quốc'),
('7310601', 'Quốc tế học'),
('7310602', 'Châu Á học'),
('7310607', 'Thái Bình Dương học'),
('7310608', 'Đông phương học'),
('7310612', 'Trung Quốc học'),
('7310613', 'Nhật Bản học'),
('7310614', 'Hàn Quốc học'),
('7310620', 'Đông Nam Á học'),
('7310630', 'Việt Nam học'),
('7310631', 'Châu Á - Thái Bình Dương học'),
('7310639', 'Châu Mỹ học'),
('7310640', 'Hoa Kỳ học'),
('7320101', 'Báo chí'),
('7320104', 'Truyền thông đa phương tiện'),
('7320105', 'Truyền thông đại chúng'),
('7320106', 'Công nghệ truyền thông'),
('7320107', 'Truyền thông quốc tế'),
('7320108', 'Quan hệ công chúng'),
('7320109', 'Truyền thông doanh nghiệp'),
('7320110', 'Quảng cáo'),
('7320111', 'Truyền thông số'),
('7320201', 'Thông tin - thư viện'),
('7320205', 'Quản lý thông tin'),
('7320303', 'Lưu trữ học'),
('7320303HCM', 'Lưu trữ học'),
('7320305', 'Bảo tàng học'),
('7320401', 'Xuất bản'),
('7320402', 'Kinh doanh xuất bản phẩm'),
('7329001', 'Công nghệ đa phương tiện'),
('73401a1', 'Kinh doanh số'),
('7340101', 'Quản trị kinh doanh'),
('7340102', 'Quản trị - Luật'),
('7340108', 'Quản lý'),
('7340114', 'Digital Marketing'),
('7340115', 'Marketing'),
('7340116', 'Bất động sản'),
('7340120', 'Kinh doanh quốc tế'),
('7340121', 'Kinh doanh thương mại'),
('7340122', 'Thương mại điện tử'),
('7340123', 'Kinh doanh thời trang và dệt may'),
('7340124', 'Quản trị và Kinh doanh quốc tế'),
('7340125', 'Phân tích dữ liệu kinh doanh'),
('7340129', 'Quản trị kinh doanh thực phẩm'),
('7340129_td', 'Quản trị bệnh viện'),
('7340201', 'Tài chính - Ngân hàng'),
('7340202', 'Tài chính và Kế toán'),
('7340203', 'Tài chính công'),
('7340204', 'Bảo hiểm'),
('7340205', 'Công nghệ tài chính'),
('7340206', 'Tài chính quốc tế'),
('7340207', 'Bảo hiểm - tài chính'),
('7340301', 'Kế toán'),
('7340302', 'Kiểm toán'),
('7340303', 'Kế toán, Phân tích và Kiểm toán'),
('7340401', 'Khoa học quản lý'),
('7340403', 'Quản lý công'),
('7340404', 'Quản trị nhân lực'),
('7340404QN', 'Quản trị nhân lực'),
('7340405', 'Hệ thống thông tin quản lý'),
('7340406', 'Quản trị văn phòng'),
('7340406HCM', 'Quản trị văn phòng'),
('7340406QN', 'Quản trị văn phòng'),
('7340408', 'Quan hệ lao động'),
('7340409', 'Quản lý dự án'),
('7340410', 'Quản trị công nghệ truyền thông'),
('7340411', 'Quản lý và phát triển nguồn nhân lực'),
('7340412', 'Quản trị sự kiện'),
('7340415_td', 'Kinh doanh số'),
('7340418', 'Quản lý và phát triển du lịch'),
('7340420', 'Khoa học dữ liệu và phân tích kinh doanh'),
('7349001', 'Quản trị thương hiệu'),
('7349002', 'Quản lý giải trí và sự kiện'),
('7380101', 'Luật'),
('7380101HCM', 'Luật'),
('7380101QN', 'Luật'),
('7380101-01', 'Thanh tra'),
('7380101-01QN', 'Thanh tra'),
('7380102', 'Luật hiến pháp và luật hành chính'),
('7380103', 'Luật dân sự và tố tụng dân sự'),
('7380104', 'Luật hình sự và tố tụng hình sự'),
('7380107', 'Luật kinh tế'),
('7380108', 'Luật quốc tế'),
('7380109', 'Luật Thương mại Quốc tế'),
('7380110', 'Luật Kinh doanh'),
('7420101', 'Sinh học'),
('7420201', 'Công nghệ sinh học'),
('7420202', 'Kỹ thuật sinh học'),
('7420203', 'Sinh học ứng dụng'),
('7420204', 'Khoa học Y Sinh'),
('7420205', 'Công nghệ sinh học y dược'),
('7420207', 'Công nghệ thẩm mỹ'),
('7420215', 'Công nghệ sinh dược'),
('7429001', 'Quản trị Công nghệ sinh học'),
('7429002', 'Sinh dược học'),
('74401a1', 'Công nghệ bán dẫn'),
('7440101', 'Thiên văn học'),
('7440102', 'Vật lý học'),
('7440106', 'Vật lý nguyên tử và hạt nhân'),
('7440107', 'Công nghệ vật lý điện tử tin học'),
('7440110', 'Cơ học'),
('7440112', 'Hoá học'),
('7440122', 'Khoa học vật liệu'),
('74402a1', 'Khoa học quản lý và kinh tế đất đai'),
('7440201', 'Địa chất học'),
('7440212', 'Bản đồ học'),
('7440217', 'Địa lý tự nhiên'),
('7440221', 'Biến đổi khí hậu'),
('7440222', 'Khí tượng và khí hậu học'),
('7440224', 'Thuỷ văn học'),
('7440225', 'Tài nguyên và môi trường nước'),
('7440228', 'Hải dương học'),
('7440229', 'Quản lý và phân tích dữ liệu khoa học'),
('7440230', 'Khoa học thông tin địa không gian'),
('7440298', 'Biến đổi khí hậu và phát triển bền vững'),
('7440299', 'Khí tượng thủy văn biển'),
('7440301', 'Khoa học môi trường'),
('7460101', 'Toán học'),
('7460107', 'Khoa học tính toán'),
('7460108', 'Khoa học dữ liệu'),
('7460112', 'Toán ứng dụng'),
('7460115', 'Toán cơ'),
('7460117', 'Toán tin'),
('7460201', 'Thống kê'),
('7480101', 'Khoa học máy tính'),
('7480102', 'Mạng máy tính và truyền thông dữ liệu'),
('7480103', 'Kỹ thuật phần mềm'),
('7480104', 'Hệ thống thông tin'),
('7480106', 'Kỹ thuật máy tính'),
('7480107', 'Trí tuệ nhân tạo'),
('7480107TD', 'Quản trị và phân tích dữ liệu'),
('7480108', 'Công nghệ kỹ thuật máy tính'),
('7480110', 'Máy tính và khoa học thông tin'),
('7480111', 'Tin học và kỹ thuật máy tính'),
('7480112', 'Khoa học dữ liệu và trí tuệ nhân tạo'),
('7480113', 'Khoa học máy tính và thông tin'),
('7480118', 'Hệ thống nhúng và IoT'),
('7480201', 'Công nghệ thông tin'),
('7480202', 'An toàn thông tin'),
('7480203', 'Kỹ thuật dữ liệu'),
('7480204', 'Khoa học và Kỹ thuật Máy tính'),
('7480205', 'Trí tuệ nhân tạo và Khoa học dữ liệu'),
('7480206', 'Địa tin học'),
('7480207', 'Trí tuệ nhân tạo'),
('7480208', 'An ninh mạng'),
('7480209', 'Công nghệ tài chính và kinh doanh số'),
('7480210', 'Công nghệ thông tin ứng dụng'),
('7480298', 'Khoa học dữ liệu'),
('7489001', 'Công nghệ đổi mới sáng tạo'),
('7510101', 'Công nghệ kỹ thuật kiến trúc'),
('7510102', 'Công nghệ kỹ thuật công trình xây dựng'),
('7510103', 'Công nghệ kỹ thuật xây dựng'),
('7510104', 'Công nghệ kỹ thuật giao thông'),
('7510105', 'Công nghệ kỹ thuật vật liệu xây dựng'),
('7510106', 'Hệ thống kỹ thuật công trình xây dựng'),
('7510201', 'Công nghệ kỹ thuật cơ khí'),
('7510202', 'Công nghệ chế tạo máy'),
('7510203', 'Công nghệ kỹ thuật cơ - điện tử'),
('7510205', 'Công nghệ kỹ thuật ô tô'),
('7510206', 'Công nghệ kỹ thuật nhiệt'),
('7510207', 'Công nghệ kỹ thuật tàu thủy'),
('7510208', 'Năng lượng tái tạo'),
('7510209', 'Robot và trí tuệ nhân tạo'),
('7510210', 'Điện lạnh và điều hòa không khí'),
('7510211', 'Bảo dưỡng công nghiệp'),
('7510212', 'Công nghệ ô tô và giao thông thông minh'),
('7510300', 'Công nghệ kỹ thuật điện tử - tin học công nghiệp'),
('7510301', 'Công nghệ kỹ thuật điện, điện tử'),
('7510302', 'Công nghệ kỹ thuật điện tử – viễn thông'),
('7510303', 'Công nghệ kỹ thuật điều khiển và tự động hoá'),
('7510304', 'IOT và Trí tuệ nhân tạo ứng dụng'),
('7510306', 'Tự động hóa và tin học'),
('7510401', 'Công nghệ kỹ thuật hóa học'),
('7510402', 'Công nghệ vật liệu'),
('7510403', 'Công nghệ kỹ thuật năng lượng'),
('7510404', 'Kỹ thuật hoá phân tích'),
('7510406', 'Công nghệ kỹ thuật môi trường'),
('7510407', 'Công nghệ kỹ thuật hạt nhân'),
('7510410', 'Công nghệ quan trắc và giám sát tài nguyên môi trường'),
('7510601', 'Quản lý công nghiệp'),
('7510602', 'Quản lý năng lượng'),
('7510604', 'Kinh tế công nghiệp'),
('7510605', 'Logistics và quản lý chuỗi cung ứng'),
('7510606', 'Quản trị môi trường Doanh nghiệp'),
('7510701', 'Công nghệ dầu khí và khai thác dầu'),
('7510801', 'Công nghệ Kỹ thuật In'),
('7519001', 'Công nghệ hàng không vũ trụ'),
('7519002', 'Công nghệ nông nghiệp'),
('7519003', 'Công nghệ kỹ thuật khuôn mẫu'),
('7519004', 'Thiết kế cơ khí và kiểu dáng công nghiệp'),
('7519005', 'Công nghệ kỹ thuật cơ điện tử ô tô'),
('7519007', 'Công nghệ Kỹ thuật năng lượng tái tạo'),
('7520101', 'Cơ kỹ thuật'),
('7520103', 'Kỹ thuật cơ khí'),
('7520107', 'Kỹ thuật Robot'),
('7520114', 'Kỹ thuật cơ điện tử'),
('7520115', 'Kỹ thuật nhiệt'),
('7520116', 'Kỹ thuật cơ khí động lực'),
('7520117', 'Kỹ thuật công nghiệp'),
('7520118', 'Kỹ thuật hệ thống công nghiệp'),
('7520119', 'Kỹ thuật cơ điện tử thông minh và robot'),
('7520120', 'Kỹ thuật hàng không'),
('7520121', 'Kỹ thuật không gian'),
('7520122', 'Kỹ thuật tàu thuỷ'),
('7520123', 'Khoa học Vũ trụ và Công nghệ vệ tinh'),
('7520130', 'Kỹ thuật ô tô'),
('7520137', 'Kỹ thuật In'),
('7520138', 'Kỹ thuật hàng hải'),
('7520139', 'Kĩ thuật hệ thống công nghiệp và logistics'),
('7520141', 'Công nghệ ô tô điện'),
('75202a1', 'Thiết kế vi mạch'),
('7520201', 'Kỹ thuật điện'),
('7520202', 'Thiết kế vi mạch'),
('7520204', 'Kỹ thuật ra đa - dẫn đường'),
('7520205', 'Kỹ thuật thuỷ âm'),
('7520206', 'Kỹ thuật biển'),
('7520207', 'Kỹ thuật điện tử - viễn thông'),
('7520208', 'Công nghệ internet vạn vật (IoT)'),
('7520209', 'Truyền thông số và Kỹ thuật đa phương tiện'),
('7520210', 'Kỹ thuật điện tử và tin học'),
('7520212', 'Kỹ thuật y sinh'),
('7520215', 'Kỹ thuật điện, điện tử'),
('7520216', 'Kỹ thuật điều khiển và tự động hoá'),
('7520217', 'Kỹ thuật Robot'),
('7520218', 'Kỹ thuật Robot và Trí tuệ nhân tạo'),
('7520219', 'Hệ thống giao thông thông minh'),
('7520220', 'Kỹ thuật thiết kế vi mạch'),
('7520301', 'Kỹ thuật hoá học'),
('7520309', 'Kỹ thuật vật liệu'),
('7520310', 'Kỹ thuật vật liệu kim loại'),
('7520311', 'Kỹ thuật hóa phân tích'),
('7520312', 'Kỹ thuật dệt'),
('7520320', 'Kỹ thuật môi trường'),
('7520401', 'Vật lý kỹ thuật'),
('7520402', 'Kỹ thuật hạt nhân'),
('7520403', 'Vật lý y khoa'),
('7520406', 'Kỹ thuật năng lượng'),
('7520408', 'Công nghệ bán dẫn'),
('7520501', 'Kỹ thuật địa chất'),
('7520502', 'Kỹ thuật địa vật lý'),
('7520503', 'Kỹ thuật trắc địa - bản đồ'),
('7520505', 'Đá quý, Đá mỹ nghệ'),
('7520601', 'Kỹ thuật mỏ'),
('7520602', 'Kỹ thuật thăm dò và khảo sát'),
('7520604', 'Kỹ thuật dầu khí'),
('7520605', 'Kỹ thuật khí thiên nhiên'),
('7520606', 'Công nghệ số trong thăm dò và khai thác tài nguyên thiên nhiên'),
('7520607', 'Kỹ thuật tuyển khoáng'),
('75290a1', 'Thiết kế công nghiệp và Đồ họa'),
('7529001', 'Kỹ thuật biển'),
('7540101', 'Công nghệ thực phẩm'),
('7540102', 'Kỹ thuật thực phẩm'),
('7540103', 'Công nghệ hóa thực phẩm'),
('7540104', 'Công nghệ sau thu hoạch'),
('7540105', 'Công nghệ chế biến thuỷ sản'),
('7540106', 'Đảm bảo chất lượng và an toàn thực phẩm'),
('7540108', 'Công nghệ và kinh doanh thực phẩm'),
('7540110', 'Khoa học và công nghệ thực phẩm'),
('7540118QTD', 'Công nghệ thực phẩm và sức khỏe'),
('7540202', 'Công nghệ sợi, dệt'),
('7540203', 'Công nghệ vật liệu dệt, may'),
('7540204', 'Công nghệ dệt, may'),
('7540206', 'Công nghệ da giày'),
('7540209', 'Công nghệ may'),
('7549001', 'Công nghệ chế biến lâm sản'),
('7549002', 'Kỹ nghệ gỗ và nội thất'),
('7580101', 'Kiến trúc'),
('7580102', 'Kiến trúc cảnh quan'),
('7580103', 'Kiến trúc nội thất'),
('7580104', 'Kiến trúc đô thị'),
('7580105', 'Quy hoạch vùng và đô thị'),
('7580106', 'Quản lý đô thị và công trình'),
('7580107', 'Quản lý đô thị'),
('7580108', 'Thiết kế nội thất'),
('7580109', 'Quản lý phát triển đô thị và bất động sản'),
('7580110', 'Thiết kế đô thị'),
('7580111', 'Bảo tồn di sản kiến trúc - đô thị'),
('7580112', 'Đô thị học'),
('7580201', 'Kỹ thuật xây dựng'),
('7580202', 'Kỹ thuật xây dựng công trình thủy'),
('7580203', 'Kỹ thuật xây dựng công trình biển'),
('7580204', 'Xây dựng công trình ngầm thành phố và Hệ thống tàu điện ngầm'),
('7580205', 'Kỹ thuật xây dựng công trình giao thông'),
('7580210', 'Kỹ thuật cơ sở hạ tầng'),
('7580211', 'Địa kỹ thuật xây dựng'),
('7580212', 'Kỹ thuật tài nguyên nước'),
('7580213', 'Kỹ thuật cấp thoát nước'),
('7580215', 'Kỹ thuật an toàn giao thông'),
('7580301', 'Kinh tế xây dựng'),
('7580302', 'Quản lý xây dựng'),
('7589001', 'Thiết kế xanh'),
('7620101', 'Nông nghiệp'),
('7620102', 'Khuyến nông'),
('7620103', 'Khoa học đất'),
('7620105', 'Chăn nuôi'),
('7620106', 'Chăn nuôi thú y'),
('7620108', 'Phân bón và dinh dưỡng cây trồng'),
('7620109', 'Nông học'),
('7620110', 'Khoa học cây trồng'),
('7620112', 'Bảo vệ thực vật'),
('7620113', 'Công nghệ rau hoa quả và cảnh quan'),
('7620114', 'Kinh doanh nông nghiệp'),
('7620115', 'Kinh tế nông nghiệp'),
('7620116', 'Phát triển nông thôn'),
('7620118', 'Nông nghiệp công nghệ cao'),
('7620119', 'Kinh doanh và Khởi nghiệp Nông thôn'),
('7620122', 'Nông nghiệp thông minh và bền vững'),
('7620122QTD', 'Nông nghiệp thông minh và bền vững'),
('7620201', 'Lâm học'),
('7620202', 'Lâm nghiệp đô thị'),
('7620205', 'Lâm sinh'),
('7620210', 'Lâm nghiệp'),
('7620211', 'Quản lý tài nguyên rừng'),
('7620301', 'Nuôi trồng thuỷ sản'),
('7620302', 'Bệnh học thủy sản'),
('7620303', 'Khoa học thủy sản'),
('7620304', 'Khai thác thuỷ sản'),
('7620305', 'Quản lý thủy sản'),
('7640101', 'Thú y'),
('7720101', 'Y khoa'),
('7720110', 'Y học dự phòng'),
('7720115', 'Y học cổ truyền'),
('7720201', 'Dược học'),
('7720202', 'Công nghệ dược phẩm'),
('7720203', 'Hoá dược'),
('7720301', 'Điều dưỡng'),
('7720301A', 'Điều dưỡng đa khoa'),
('7720301B', 'Điều dưỡng nha khoa'),
('7720301C', 'Điều dưỡng gây mê hồi sức'),
('7720301D', 'Điều dưỡng phụ sản'),
('7720302', 'Hộ sinh'),
('7720399', 'Dụng cụ chỉnh hình chân tay giả'),
('7720401', 'Dinh dưỡng'),
('7720402', 'Dinh dưỡng và khoa học thực phẩm'),
('7720497', 'Dinh dưỡng và khoa học thực phẩm'),
('7720501', 'Răng - Hàm - Mặt'),
('7720502', 'Kỹ thuật phục hình răng'),
('7720601', 'Kỹ thuật xét nghiệm y học'),
('7720602', 'Kỹ thuật hình ảnh y học'),
('7720603', 'Kỹ thuật phục hồi chức năng'),
('7720604', 'Vật lý trị liệu'),
('7720605', 'Hoạt động trị liệu'),
('7720606', 'Ngôn ngữ trị liệu'),
('7720607', 'Kỹ thuật y học thể dục thể thao'),
('7720608', 'Dụng cụ chỉnh hình chân tay giả'),
('7720609', 'Khúc xạ nhãn khoa'),
('7720610', 'Kỹ thuật gây mê hồi sức'),
('7720699', 'Khúc xạ nhãn khoa'),
('7720701', 'Y tế công cộng'),
('7720801', 'Tổ chức và quản lý y tế'),
('7720802', 'Quản lý bệnh viện'),
('7729001', 'Y sinh học thể dục thể thao'),
('7760101', 'Công tác xã hội'),
('7760102', 'Công tác thanh thiếu niên'),
('7760103', 'Hỗ trợ giáo dục người khuyết tật'),
('7760104', 'Dân số và phát triển'),
('7810101', 'Du lịch'),
('7810102', 'Du lịch điện tử'),
('7810103', 'Quản trị dịch vụ du lịch và lữ hành'),
('7810104', 'Quản trị du lịch và khách sạn'),
('7810105', 'Du lịch địa chất'),
('7810106', 'Du lịch văn hóa'),
('7810201', 'Quản trị khách sạn'),
('7810202', 'Quản trị nhà hàng và Dịch vụ ăn uống'),
('7810203', 'Quản trị Khách sạn - Nhà hàng'),
('7810204', 'Quản lý Du lịch Quốc tế (CTTT)'),
('7810301', 'Quản lý thể dục thể thao'),
('7810302', 'Huấn luyện thể thao'),
('7810303', 'Goft'),
('7810501', 'Kinh tế gia đình'),
('7810502', 'Kỹ thuật nữ công'),
('7819009', 'Khoa học dinh dưỡng và ẩm thực'),
('7819010', 'Khoa học chế biến món ăn'),
('7840101', 'Khai thác vận tải'),
('7840102', 'Quản lý hoạt động bay'),
('7840104', 'Kinh tế vận tải'),
('7840106', 'Khoa học hàng hải'),
('7840110', 'Quản lý và vận hành hạ tầng'),
('7850101', 'Quản lý tài nguyên và môi trường'),
('7850102', 'Kinh tế tài nguyên thiên nhiên'),
('7850103', 'Quản lý đất đai'),
('7850104', 'Du lịch sinh thái'),
('7850105', 'Quản lý an toàn, sức khỏe và môi trường'),
('7850106', 'Quản lý tài nguyên thiên nhiên'),
('7850110', 'Quản lý phát triển đô thị và bất động sản'),
('7850118', 'Quản lý bất động sản'),
('7850195', 'Quản lý tổng hợp tài nguyên nước'),
('7850196', 'Quản lý tài nguyên khoáng sản'),
('7850197', 'Quản lý tài nguyên và môi trường biển đảo'),
('7850198', 'Quản lý tài nguyên nước'),
('7850199', 'Quản lý biển'),
('7850201', 'Bảo hộ lao động'),
('7850202', 'An toàn, Vệ sinh lao động'),
('7859002', 'Tài nguyên và du lịch sinh thái'),
('7859003', 'Môi trường, Sức khỏe và An toàn'),
('7859007', 'Cảnh quan và kỹ thuật hoa viên'),
('7860101', 'Trinh sát an ninh'),
('7860102', 'Trinh sát cảnh sát'),
('7860103', 'Trinh sát kỹ thuật'),
('7860104', 'Điều tra hình sự'),
('7860107', 'Kỹ thuật Công an nhân dân'),
('7860108', 'Kỹ thuật hình sự'),
('7860109', 'Quản lý nhà nước về an ninh trật tự'),
('7860110', 'Quản lý trật tự an toàn giao thông'),
('7860111', 'Thi hành án hình sự và hỗ trợ tư pháp'),
('7860112', 'Tham mưu, chỉ huy công an nhân dân'),
('7860113', 'Phòng cháy chữa cháy và cứu nạn cứu hộ'),
('7860114', 'An ninh mạng và phòng, chống tội phạm sử dụng công nghệ cao'),
('7860116', 'Hậu cần công an nhân dân'),
('7860117', 'Tình báo an ninh'),
('7860201', 'Chỉ huy tham mưu Lục quân'),
('7860202', 'Chỉ huy tham mưu Hải quân'),
('7860203', 'Chỉ huy tham mưu Không quân'),
('7860204', 'Chỉ huy tham mưu Phòng không'),
('7860205', 'Chỉ huy tham mưu Pháo binh'),
('7860206', 'Chỉ huy tham mưu Tăng - thiết giáp'),
('7860207', 'Chỉ huy tham mưu Đặc công'),
('7860214', 'Biên phòng'),
('7860215', 'Chỉ huy tham mưu tác chiến không gian mạng'),
('7860217', 'Tình báo quân sự'),
('7860218', 'Hậu cần quân sự'),
('7860219', 'Chỉ huy, tham mưu thông tin'),
('7860220', 'Chỉ huy, quản lý kỹ thuật'),
('7860221', 'Chỉ huy, quản lý kỹ thuật'),
('7860222', 'Quân sự cơ sở'),
('7860226', 'Chỉ huy kỹ thuật Phòng không'),
('7860227', 'Chỉ huy kỹ thuật Tăng - thiết giáp'),
('7860228', 'Chỉ huy kỹ thuật Công binh'),
('7860229', 'Chỉ huy kỹ thuật Hoá học'),
('7860231', 'Trinh sát kỹ thuật'),
('7860232', 'Chỉ huy kỹ thuật Hải quân'),
('7860233', 'Chỉ huy kỹ thuật tác chiến điện tử'),
('7900101', 'Quản trị doanh nghiệp và công nghệ'),
('7900102', 'Marketing và truyền thông'),
('7900103', 'Quản trị nhân lực và nhân tài'),
('7900104', 'Kinh tế tài chính'),
('7900189', 'Quản trị và An ninh'),
('7900204', 'Quản trị đô thị thông minh và bền vững'),
('7900205', 'Quản trị tài nguyên di sản'),
('7903124', 'Kinh tế - Tài chính'),
('7904492', 'Khoa học & Quản lí môi trường (CTTT)'),
('7905419', 'Công nghệ thực phẩm (CTTT)'),
('7906425', 'Kinh tế nông nghiệp (CTTT)'),
('7908532', 'Quản lý tài nguyên thiên nhiên'),
('81401a1', 'Khoa học giáo dục'),
('8140101', 'Giáo dục học'),
('8140108', 'Giáo dục và Phát triển cộng đồng'),
('8140110', 'Lý luận và phương pháp dạy học'),
('8140111', 'Lý luận và phương pháp dạy học bộ môn'),
('8140112', 'Quản trị trường học'),
('8140113', 'Giáo dục và Phát triển cộng đồng'),
('8140114', 'Quản lý giáo dục'),
('8140115', 'Đo lường và đánh giá trong giáo dục'),
('8140116', 'Thiết kế phương tiện giáo dục, giảng dạy'),
('8140117', 'Giáo dục quốc tế và so sánh'),
('8140118', 'Giáo dục đặc biệt'),
('8140119', 'Sư phạm Kỹ thuật Điện'),
('8140120', 'Sư phạm Kỹ thuật Ô tô'),
('8140121', 'Quản trị trường phổ thông'),
('8140202', 'Lý luận và phương pháp dạy học âm nhạc'),
('8210101', 'Lý luận và lịch sử mỹ thuật'),
('8210102', 'Mỹ thuật tạo hình'),
('8210201', 'Âm nhạc học'),
('8210202', 'Nghệ thuật âm nhạc'),
('8210206', 'Quản lý nghệ thuật'),
('8210210', 'Biểu diễn nhạc cụ truyền thống'),
('8210221', 'Lý luận và lịch sử sân khấu'),
('8210222', 'Nghệ thuật sân khấu'),
('8210231', 'Lý luận và lịch sử điện ảnh, truyền hình'),
('8210232', 'Nghệ thuật điện ảnh, truyền hình'),
('8210401', 'Lý luận và lịch sử mỹ thuật ứng dụng'),
('8210402', 'Thiết kế công nghiệp'),
('8210403', 'Thiết kế đồ họa'),
('8210404', 'Thiết kế thời trang'),
('8210406', 'Thiết kế mỹ thuật sân khấu, điện ảnh'),
('8210410', 'Mỹ thuật ứng dụng'),
('8220102', 'Ngôn ngữ Việt Nam'),
('8220104', 'Hán Nôm'),
('8220109', 'Ngôn ngữ các dân tộc thiểu số Việt Nam'),
('8220120', 'Lý luận văn học'),
('8220121', 'Văn học Việt Nam'),
('8220125', 'Văn học dân gian'),
('8220201', 'Ngôn ngữ Anh'),
('8220202', 'Ngôn ngữ Nga'),
('8220203', 'Ngôn ngữ Pháp'),
('8220204', 'Ngôn ngữ Trung Quốc'),
('8220205', 'Ngôn ngữ Đức'),
('8220209', 'Ngôn ngữ Nhật'),
('8220210', 'Ngôn ngữ Hàn Quốc'),
('8220214.01QTD', 'Ngôn ngữ học ứng dụng tiếng Anh'),
('8220241', 'Ngôn ngữ học so sánh, đối chiếu'),
('8220242', 'Văn học nước ngoài'),
('8222024', 'Nhân văn VII Ngôn ngữ học so sánh, đối chiếu'),
('82290a1', 'Công nghiệp văn hóa và sáng tạo'),
('8229001', 'Triết học'),
('8229008', 'Chủ nghĩa xã hội khoa học'),
('8229009', 'Tôn giáo học'),
('8229011', 'Lịch sử thế giới'),
('8229012', 'Lịch sử phong trào cộng sản, công nhân quốc tế và giải phóng dân tộc'),
('8229013', 'Lịch sử Việt Nam'),
('8229015', 'Lịch sử Đảng Cộng sản Việt Nam'),
('8229017', 'Khảo cổ học'),
('8229020', 'Ngôn ngữ học'),
('8229030', 'Văn học'),
('8229031', 'Văn học so sánh'),
('8229040', 'Văn hoá học'),
('8229041', 'Văn hoá dân gian'),
('8229042', 'Quản lý văn hoá'),
('8229043', 'Văn hóa so sánh'),
('8229047', 'Di sản học'),
('8310101', 'Kinh tế học'),
('8310102', 'Kinh tế chính trị'),
('8310104', 'Kinh tế đầu tư'),
('8310105', 'Kinh tế phát triển'),
('8310106', 'Kinh tế quốc tế'),
('8310107', 'Thống kê kinh tế'),
('8310108', 'Toán kinh tế'),
('8310110', 'Quản lý kinh tế'),
('8310201', 'Chính trị học'),
('8310202', 'Xây dựng Đảng và Chính quyền nhà nước'),
('8310204', 'Hồ Chí Minh học'),
('8310205', 'Quản lý nhà nước'),
('8310206', 'Quan hệ quốc tế'),
('8310301', 'Xã hội học'),
('8310302', 'Nhân học'),
('8310310', 'Dân tộc học'),
('8310313', 'Phát triển bền vững'),
('8310315', 'Phát triển con người'),
('8310317', 'Quyền con người'),
('8310401', 'Tâm lý học'),
('8310402', 'Tâm lý học lâm sàng'),
('8310403', 'Tham vấn học đường'),
('8310501', 'Địa lý học'),
('8310601', 'Quốc tế học'),
('8310602', 'Châu Á học'),
('8310608', 'Đông phương học'),
('8310612', 'Trung Quốc học'),
('8310613', 'Nhật Bản học'),
('8310614', 'Hàn Quốc học'),
('8310620', 'Đông Nam Á học'),
('8310630', 'Việt Nam học'),
('8319043', 'Văn hóa so sánh'),
('8320101', 'Báo chí học'),
('8320105', 'Truyền thông đại chúng'),
('8320107', 'Truyền thông quốc tế'),
('8320108', 'Quan hệ công chúng'),
('8320202', 'Thông tin học'),
('8320203', 'Khoa học thư viện'),
('8320303', 'Lưu trữ học'),
('8320305', 'Bảo tàng học'),
('8320401', 'Xuất bản'),
('83401a1', 'Thương mại điện tử'),
('8340101', 'Quản trị kinh doanh'),
('8340115', 'Marketing'),
('8340120', 'Kinh doanh quốc tế'),
('8340121', 'Kinh doanh thương mại'),
('8340129_td', 'Quản trị bệnh viện'),
('8340130', 'Quản trị bệnh viện'),
('8340201', 'Tài chính - Ngân hàng'),
('8340202', 'Quản trị tài chính'),
('8340204', 'Bảo hiểm'),
('8340205', 'Công nghệ tài chính'),
('8340301', 'Kế toán'),
('8340401', 'Khoa học quản lý'),
('8340402', 'Chính sách công'),
('8340403', 'Quản lý công'),
('8340404', 'Quản trị nhân lực'),
('8340405', 'Hệ thống thông tin quản lý'),
('8340406', 'Quản trị văn phòng'),
('8340408', 'Lãnh đạo học'),
('8340410', 'Quản lý kinh tế trình độ thạc sĩ'),
('8340412', 'Quản lý khoa học và công nghệ'),
('8340417', 'Quản lý an toàn và sức khoẻ nghề nghiệp'),
('8340418', 'Quản lý du lịch bền vững'),
('8349010', 'Quản lý đô thị'),
('8380101', 'Luật'),
('8380102', 'Luật hiến pháp và luật hành chính'),
('8380103', 'Luật dân sự và tố tụng dân sự'),
('8380104', 'Luật hình sự và tố tụng hình sự'),
('8380105', 'Tội phạm học và phòng ngừa tội phạm'),
('8380106', 'Lý luận và lịch sử nhà nước và pháp luật'),
('8380107', 'Luật kinh tế'),
('8380108', 'Luật quốc tế'),
('8380109', 'Pháp luật về quyền con người'),
('8380110', 'Quản trị nhà nước và phòng, chống tham nhũng'),
('8420101', 'Sinh học'),
('8420102', 'Nhân chủng học'),
('8420103', 'Động vật học'),
('8420107', 'Vi sinh vật học'),
('8420108', 'Thuỷ sinh vật học'),
('8420111', 'Thực vật học'),
('8420114', 'Sinh học thực nghiệm'),
('8420116', 'Hoá sinh học'),
('8420120', 'Sinh thái học'),
('8420121', 'Di truyền học'),
('8420201', 'Công nghệ sinh học'),
('84401a1', 'Công nghệ bán dẫn'),
('8440101', 'Thiên văn học'),
('8440103', 'Vật lý lý thuyết và vật lý toán'),
('8440104', 'Vật lý chất rắn'),
('8440105', 'Vật lý vô tuyến và điện tử'),
('8440106', 'Vật lý nguyên tử và hạt nhân'),
('8440107', 'Cơ học vật rắn'),
('8440108', 'Cơ học chất lỏng và chất khí'),
('8440109', 'Cơ học'),
('8440110', 'Quang học'),
('8440111', 'Vật lý địa cầu'),
('8440112', 'Hoá học'),
('8440113', 'Hoá vô cơ'),
('8440114', 'Hoá hữu cơ'),
('8440118', 'Hoá phân tích'),
('8440119', 'Hoá lí thuyết và hoá lí'),
('8440120', 'Hóa môi trường'),
('8440122', 'Khoa học vật liệu'),
('8440130.07', 'Vật lí nhiệt'),
('8440201', 'Địa chất học'),
('8440201.03', 'Địa chất môi trường'),
('8440202', 'Địa tin học'),
('8440205', 'Khoáng vật học và địa hóa học'),
('8440210', 'Địa vật lí'),
('8440212', 'Bản đồ học'),
('8440214', 'Bản đồ, viễn thám và hệ thông tin địa lý'),
('8440217', 'Địa lí tự nhiên'),
('8440218', 'Địa mạo và cổ địa lý'),
('8440220', 'Địa lý tài nguyên và môi trường'),
('8440221', 'Biến đổi khí hậu'),
('8440222', 'Khí tượng và khí hậu học'),
('8440224', 'Thuỷ văn học'),
('8440228', 'Hải dương học'),
('8440301', 'Khoa học môi trường'),
('8440301.04', 'Môi trường và PTBV'),
('8440302', 'Quản lý an toàn, sức khoẻ và môi trường'),
('8440304', 'Quản lý, an toàn và sức khỏe môi trường'),
('84490a1', 'Khoa học tích hợp'),
('8460101', 'Toán học'),
('8460102', 'Toán giải tích'),
('8460103', 'Phương trình vi phân và tích phân'),
('8460104', 'Đại số và lí thuyết số'),
('8460105', 'Hình học và tôpô'),
('8460106', 'Lí thuyết xác suất và thống kê toán học'),
('8460107', 'Khoa học tính toán'),
('8460108', 'Khoa học dữ liệu'),
('8460110', 'Cơ sở toán học cho tin học'),
('8460112', 'Toán ứng dụng'),
('8460113', 'Phương pháp toán sơ cấp'),
('8460117', 'Toán tin'),
('8460201', 'Thống kê'),
('8480101', 'Khoa học máy tính'),
('8480102', 'Mạng máy tính và truyền thông dữ liệu'),
('8480103', 'Kỹ thuật phần mềm'),
('8480104', 'Hệ thống thông tin'),
('8480106', 'Kỹ thuật máy tính'),
('8480107', 'Trí tuệ nhân tạo'),
('8480109', 'Khoa học dữ liệu'),
('8480201', 'Công nghệ thông tin'),
('8480202', 'An toàn thông tin'),
('8480204', 'Quản lý công nghệ thông tin'),
('8480205', 'Quản lý Hệ thống thông tin'),
('8480206', 'Địa tin học'),
('8510601', 'Quản lý công nghiệp'),
('8510602', 'Quản lý năng lượng'),
('8510605', 'Logistics và quản lý chuỗi cung ứng'),
('8520101', 'Cơ kỹ thuật'),
('8520103', 'Kỹ thuật cơ khí'),
('8520114', 'Kỹ thuật cơ điện tử'),
('8520115', 'Kỹ thuật nhiệt'),
('8520116', 'Kỹ thuật cơ khí động lực'),
('8520117', 'Kỹ thuật công nghiệp'),
('8520118', 'Kỹ thuật hệ thống công nghiệp'),
('8520120', 'Kỹ thuật hàng không'),
('8520121', 'Kỹ thuật không gian'),
('8520122', 'Kỹ thuật tàu thuỷ'),
('8520130', 'Kỹ thuật ô tô'),
('8520135', 'Kỹ thuật năng lượng'),
('8520137', 'Kỹ thuật hàng hải'),
('8520138', 'Kỹ thuật in'),
('85202a1', 'Thiết kế vi mạch'),
('8520201', 'Kỹ thuật điện'),
('8520203', 'Kỹ thuật điện tử'),
('8520204', 'Kỹ thuật rađa - dẫn đường'),
('8520208', 'Kỹ thuật viễn thông'),
('8520209', 'Kỹ thuật mật mã'),
('8520212', 'Kỹ thuật y sinh'),
('8520216', 'Kỹ thuật điều khiển và tự động hóa'),
('8520301', 'Kỹ thuật hoá học'),
('8520301.02', 'Hóa dầu'),
('8520305', 'Kỹ thuật hóa dầu và lọc dầu'),
('8520309', 'Kỹ thuật vật liệu'),
('8520320', 'Kỹ thuật môi trường'),
('8520401', 'Vật lý kỹ thuật'),
('8520402', 'Kỹ thuật hạt nhân'),
('8520501', 'Kỹ thuật địa chất'),
('8520502', 'Kỹ thuật địa vật lý'),
('8520503', 'Kỹ thuật trắc địa - bản đồ'),
('8520602', 'Kỹ thuật thăm dò và khảo sát'),
('8520603', 'Khai thác mỏ'),
('8520604', 'Kỹ thuật dầu khí'),
('8520607', 'Kỹ thuật tuyển khoáng'),
('8520608', 'Công trình biển'),
('8540101', 'Công nghệ thực phẩm'),
('8540104', 'Công nghệ sau thu hoạch'),
('8540105', 'Công nghệ chế biến thuỷ sản'),
('8540106', 'Đảm bảo chất lượng và an toàn thực phẩm'),
('8540203', 'Công nghệ vật liệu dệt, may'),
('8540204', 'Công nghệ dệt, may'),
('8549001', 'Kỹ thuật chế biến lâm sản'),
('8580101', 'Kiến trúc'),
('8580103', 'Kiến trúc nội thất'),
('8580104', 'Phát triển đô thị bền vững'),
('8580105', 'Quy hoạch vùng và đô thị'),
('8580106', 'Quản lý đô thị và công trình'),
('8580112', 'Đô thị học'),
('8580201', 'Kỹ thuật xây dựng'),
('8580202', 'Kỹ thuật xây dựng công trình thuỷ'),
('8580203', 'Kỹ thuật xây dựng công trình biển'),
('8580204', 'Kỹ thuật xây dựng công trình ngầm'),
('8580205', 'Kỹ thuật xây dựng công trình giao thông'),
('8580206', 'Kỹ thuật xây dựng công trình đặc biệt'),
('8580210', 'Kỹ thuật cơ sở hạ tầng'),
('8580211', 'Địa kỹ thuật xây dựng'),
('8580212', 'Kỹ thuật tài nguyên nước'),
('8580213', 'Kỹ thuật cấp thoát nước'),
('8580215', 'Kỹ thuật an toàn giao thông'),
('8580301', 'Kinh tế xây dựng'),
('8580302', 'Quản lý xây dựng'),
('8580408', 'Thiết kế nội thất'),
('8620103', 'Khoa học đất'),
('8620105', 'Chăn nuôi'),
('8620106', 'Chăn nuôi – thú y'),
('8620110', 'Khoa học cây trồng'),
('8620111', 'Di truyền và chọn giống cây trồng'),
('8620112', 'Bảo vệ thực vật'),
('8620115', 'Kinh tế nông nghiệp'),
('8620116', 'Phát triển nông thôn'),
('8620118', 'Hệ thống nông nghiệp'),
('8620120', 'Sinh thái nông nghiệp'),
('8620201', 'Lâm học'),
('8620205', 'Lâm sinh'),
('8620211', 'Quản lý tài nguyên rừng'),
('8620301', 'Nuôi trồng thuỷ sản'),
('8620302', 'Bệnh học thủy sản'),
('8620304', 'Khai thác thuỷ sản'),
('8620305', 'Quản lý thủy sản'),
('8620306', 'Quản lý tổng hợp vùng ven biển'),
('8640101', 'Thú y'),
('8720101', 'Khoa học y sinh'),
('8720102', 'Gây mê hồi sức'),
('8720103', 'Hồi sức cấp cứu và chống độc'),
('8720104', 'Ngoại khoa'),
('8720105', 'Sản phụ khoa'),
('8720106', 'Nhi khoa'),
('8720107', 'Nội khoa'),
('8720108', 'Ung thư'),
('8720109', 'Bệnh truyền nhiễm và các bệnh nhiệt đới'),
('8720110', 'Y học dự phòng'),
('8720111', 'Điện quang và y học hạt nhân'),
('8720113', 'Dịch tễ học thực địa'),
('8720115', 'Y học cổ truyền'),
('8720117', 'Dịch tễ học'),
('8720118', 'Dược lý và độc chất'),
('8720119', 'Phẫu thuật tạo hình, tái tạo và thẩm mỹ'),
('8720155', 'Tai - Mũi - Họng'),
('8720157', 'Mắt (Nhãn khoa)'),
('8720158', 'Khoa học thần kinh'),
('8720163', 'Y học dự phòng'),
('8720202', 'Công nghệ dược phẩm và bào chế thuốc'),
('8720203', 'Hóa dược'),
('8720205', 'Dược lý và dược lâm sàng'),
('8720206', 'Dược liệu - Dược học cổ truyền'),
('8720208', 'Hóa sinh dược'),
('8720210', 'Kiểm nghiệm thuốc và độc chất'),
('8720212', 'Tổ chức quản lý dược'),
('8720301', 'Điều dưỡng'),
('8720302', 'Hộ sinh'),
('8720401', 'Dinh dưỡng'),
('8720412', 'Tổ chức quản lý dược'),
('8720501', 'Răng - Hàm - Mặt'),
('8720601', 'Kỹ thuật xét nghiệm y học'),
('8720602', 'Kỹ thuật hình ảnh y học'),
('8720603', 'Kỹ thuật phục hồi chức năng'),
('8720701', 'Y tế công cộng'),
('8720801', 'Quản lý Y tế'),
('8720802', 'Quản lý bệnh viện'),
('8729001', 'Y học gia đình'),
('8729002', 'Giáo dục y học'),
('8729003', 'Y học Quân sự'),
('8729004', 'Y học biển'),
('8760101', 'Công tác xã hội'),
('8760102', 'Giáo dục và phát triển cộng đồng'),
('8760103', 'Hỗ trợ giáo dục người khuyết tật'),
('8810101', 'Du lịch'),
('8810102', 'Quản trị khách sạn'),
('8810103', 'Quản trị dịch vụ du lịch và lữ hành'),
('8810104', 'Quản trị khách sạn nhà hàng - Dịch vụ ăn uống'),
('8810106', 'Du lịch văn hóa'),
('8810201', 'Quản trị khách sạn'),
('8810202', 'Quản trị nhà hàng và dịch vụ ăn uống'),
('8810301', 'Quản lý thể dục thể thao'),
('8810302', 'Huấn luyện thể thao'),
('8840103', 'Tổ chức và quản lý vận tải'),
('8840106', 'Khoa học hàng hải'),
('8850101', 'Quản lý tài nguyên và môi trường'),
('8850102', 'Kinh tế tài nguyên'),
('8850103', 'Quản lý đất đai'),
('8850104', 'Quản lý biển đảo và đới bờ'),
('8850105', 'Quản lý an toàn, sức khỏe và môi trường'),
('8860101', 'Trinh sát an ninh'),
('8860102', 'Trinh sát cảnh sát'),
('8860103', 'Trinh sát kỹ thuật'),
('8860104', 'Điều tra hình sự'),
('8860107', 'Kỹ thuật Công an nhân dân'),
('8860108', 'Kỹ thuật hình sự'),
('8860109', 'Quản lý nhà nước về an ninh trật tự'),
('8860110', 'Quản lý trật tự an toàn giao thông'),
('8860111', 'Thi hành án hình sự và hỗ trợ tư pháp'),
('8860112', 'Tham mưu, chỉ huy công an nhân dân'),
('8860113', 'Phòng cháy chữa cháy và cứu nạn cứu hộ'),
('8860114', 'An ninh mạng và phòng chống tội phạm sử dụng công nghệ cao'),
('8860116', 'Hậu cần công an nhân dân'),
('8860117', 'Tình báo an ninh'),
('8860118', 'An ninh phi truyền thống'),
('8860208', 'Nghệ thuật quân sự'),
('8860209', 'Lịch sử nghệ thuật quân sự'),
('8860210', 'Chiến lược quân sự'),
('8860211', 'Chiến lược quốc phòng'),
('8860212', 'Nghệ thuật chiến dịch'),
('8860213', 'Chiến thuật'),
('8860215', 'Biên phòng'),
('8860216', 'Quản lý biên giới và cửa khẩu'),
('8860217', 'Tình báo quân sự'),
('8860218', 'Hậu cần quân sự'),
('8860220', 'Chỉ huy, quản lý kỹ thuật'),
('8860221', 'Trinh sát quân sự'),
('8900103', 'Bảo hộ lao động'),
('8900201', 'Quản trị An ninh phi truyền thống'),
('8900202', 'Biến đổi khí hậu'),
('8900203', 'Khoa học bền vững'),
('8900204', 'Quản lý phát triển đô thị'),
('8900205', 'Di sản học'),
('8900301', 'Quản trị công nghệ và phát triển doanh nghiệp'),
('9140101', 'Giáo dục học'),
('9140102', 'Lý luận và lịch sử giáo dục'),
('9140110', 'Lý luận và phương pháp dạy học'),
('9140111', 'Lý luận và phương pháp dạy học bộ môn'),
('9140114', 'Quản lý giáo dục'),
('9140115', 'Đo lường và đánh giá trong giáo dục'),
('9140116', 'Thiết kế phương tiện giáo dục, giảng dạy'),
('9140117', 'Giáo dục quốc tế và so sánh'),
('9140118', 'Giáo dục đặc biệt'),
('9210101', 'Lý luận và lịch sử mỹ thuật'),
('9210102', 'Mỹ thuật tạo hình'),
('9210201', 'Âm nhạc học'),
('9210206', 'Quản lý nghệ thuật'),
('9210221', 'Lý luận và lịch sử sân khấu'),
('9210231', 'Lý luận và lịch sử điện ảnh, truyền hình'),
('9220102', 'Ngôn ngữ Việt Nam'),
('9220104', 'Hán Nôm'),
('9220109', 'Ngôn ngữ các dân tộc thiểu số Việt Nam'),
('9220120', 'Lý luận văn học'),
('9220121', 'Văn học Việt Nam'),
('9220125', 'Văn học dân gian'),
('9220201', 'Ngôn ngữ Anh'),
('9220202', 'Ngôn ngữ Nga'),
('9220203', 'Ngôn ngữ Pháp'),
('9220204', 'Ngôn ngữ Trung Quốc'),
('9220205', 'Ngôn ngữ Đức'),
('9220209', 'Ngôn ngữ Nhật'),
('9220210', 'Ngôn ngữ Hàn Quốc'),
('9220241', 'Ngôn ngữ học so sánh, đối chiếu'),
('9220242', 'Văn học nước ngoài'),
('9222024', 'Ngôn ngữ học so sánh, đối chiếu'),
('9229001', 'Triết học'),
('9229002', 'Chủ nghĩa duy vật biện chứng và duy vật lịch sử'),
('9229004', 'Logic học'),
('9229006', 'Đạo đức học'),
('9229007', 'Mỹ học'),
('9229008', 'Chủ nghĩa xã hội khoa học'),
('9229009', 'Tôn giáo học'),
('9229011', 'Lịch sử thế giới'),
('9229012', 'Lịch sử phong trào cộng sản, công nhân quốc tế và giải phóng dân tộc'),
('9229013', 'Lịch sử Việt Nam'),
('9229015', 'Lịch sử Đảng Cộng sản Việt Nam'),
('9229017', 'Khảo cổ học'),
('9229020', 'Ngôn ngữ học'),
('9229030', 'Văn học'),
('9229040', 'Văn hoá học'),
('9229041', 'Văn hoá dân gian'),
('9229042', 'Quản lý văn hoá'),
('9229047', 'Di sản học'),
('9310101', 'Kinh tế học'),
('9310102', 'Kinh tế chính trị'),
('9310104', 'Kinh tế đầu tư'),
('9310105', 'Kinh tế phát triển'),
('9310106', 'Kinh tế quốc tế'),
('9310107', 'Thống kê kinh tế'),
('9310108', 'Toán kinh tế'),
('9310109', 'Kinh tế và quản lý tài nguyên biển'),
('9310110', 'Quản lý kinh tế'),
('9310116', 'Kinh tế và Quản lí'),
('9310201', 'Chính trị học'),
('9310202', 'Xây dựng Đảng và Chính quyền nhà nước'),
('9310204', 'Hồ Chí Minh học'),
('9310206', 'Quan hệ quốc tế'),
('9310301', 'Xã hội học'),
('9310302', 'Nhân học'),
('9310310', 'Dân tộc học'),
('9310401', 'Tâm lý học'),
('9310501', 'Địa lý học'),
('9310601', 'Quốc tế học'),
('9310608', 'Đông phương học'),
('9310612', 'Trung Quốc học'),
('9310613', 'Nhật Bản học'),
('9310620', 'Đông Nam Á học'),
('9310630', 'Việt Nam học'),
('9320101', 'Báo chí học'),
('9320105', 'Truyền thông đại chúng'),
('9320108', 'Quan hệ công chúng'),
('9320202', 'Thông tin học'),
('9320203', 'Khoa học thư viện'),
('9320303', 'Lưu trữ học'),
('9320305', 'Bảo tàng học'),
('9320401', 'Xuất bản'),
('9340101', 'Quản trị kinh doanh'),
('9340121', 'Kinh doanh thương mại'),
('9340201', 'Tài chính - Ngân hàng'),
('9340204', 'Bảo hiểm'),
('9340301', 'Kế toán'),
('9340401', 'Khoa học quản lý'),
('9340402', 'Chính sách công'),
('9340403', 'Quản lý công'),
('9340404', 'Quản trị nhân lực'),
('9340405', 'Hệ thống thông tin quản lý'),
('9340407', 'Quản trị và phát triển bền vững'),
('9340412', 'Quản lý khoa học và công nghệ'),
('9380101', 'Luật'),
('9380102', 'Luật hiến pháp và luật hành chính'),
('9380103', 'Luật dân sự và tố tụng dân sự'),
('9380104', 'Luật hình sự và tố tụng hình sự'),
('9380105', 'Tội phạm học và phòng ngừa tội phạm'),
('9380106', 'Lý luận và lịch sử nhà nước và pháp luật'),
('9380107', 'Luật kinh tế'),
('9380108', 'Luật quốc tế'),
('9389001', 'Pháp luật về quyền con người'),
('9420101', 'Sinh học'),
('9420102', 'Nhân chủng học'),
('9420103', 'Động vật học'),
('9420104', 'Sinh lý học người và động vật'),
('9420105', 'Ký sinh trùng học'),
('9420106', 'Côn trùng học'),
('9420107', 'Vi sinh vật học'),
('9420108', 'Thuỷ sinh vật học'),
('9420111', 'Thực vật học'),
('9420112', 'Sinh lý học thực vật'),
('9420113', 'Tuyến trùng học'),
('9420115', 'Lý sinh học'),
('9420116', 'Hoá sinh học'),
('9420120', 'Sinh thái học'),
('9420121', 'Di truyền học'),
('9420201', 'Công nghệ sinh học'),
('9440101', 'Thiên văn học'),
('9440103', 'Vật lý lý thuyết và vật lý toán'),
('9440104', 'Vật lý chất rắn'),
('9440105', 'Vật lý vô tuyến và điện tử'),
('9440106', 'Vật lý nguyên tử và hạt nhân'),
('9440107', 'Cơ học vật rắn'),
('9440108', 'Cơ học chất lỏng và chất khí'),
('9440109', 'Cơ học'),
('9440110', 'Quang học'),
('9440111', 'Vật lý địa cầu'),
('9440112', 'Hoá học'),
('9440113', 'Hoá vô cơ'),
('9440114', 'Hoá hữu cơ'),
('9440117', 'Hoá học các hợp chất thiên nhiên'),
('9440118', 'Hoá phân tích'),
('9440119', 'Hoá lí thuyết và hoá lí'),
('9440120', 'Hóa môi trường'),
('9440122', 'Khoa học vật liệu'),
('9440123', 'Vật liệu điện tử'),
('9440125', 'Vật liệu cao phân tử và tổ hợp'),
('9440127', 'Vật liệu quang học, quang điện tử và quang tử'),
('9440129', 'Kim loại học'),
('9440130.07', 'Vật lí nhiệt'),
('9440201', 'Địa chất học'),
('9440205', 'Khoáng vật học và địa hóa học'),
('9440210', 'Địa vật lí'),
('9440212', 'Bản đồ học'),
('9440214', 'Bản đồ, viễn thám và hệ thông tin địa lý'),
('9440217', 'Địa lí tự nhiên'),
('9440218', 'Địa mạo và cổ địa lý'),
('9440220', 'Địa lý tài nguyên và môi trường'),
('9440221', 'Biến đổi khí hậu'),
('9440222', 'Khí tượng và khí hậu học'),
('9440224', 'Thuỷ văn học'),
('9440228', 'Hải dương học'),
('9440301', 'Khoa học môi trường'),
('9440303', 'Môi trường đất và nước'),
('9440305', 'Độc học môi trường'),
('9440306', 'Bảo tồn thiên nhiên, môi trường và phát triển bền vững'),
('9460101', 'Toán học'),
('9460102', 'Toán giải tích'),
('9460103', 'Phương trình vi phân và tích phân'),
('9460104', 'Đại số và lí thuyết số'),
('9460105', 'Hình học và tôpô'),
('9460106', 'Lí thuyết xác suất và thống kê toán học'),
('9460107', 'Khoa học tính toán'),
('9460110', 'Cơ sở toán học cho tin học'),
('9460112', 'Toán ứng dụng'),
('9460117', 'Toán tin'),
('9460201', 'Thống kê'),
('9480101', 'Khoa học máy tính'),
('9480102', 'Mạng máy tính và truyền thông dữ liệu'),
('9480103', 'Kỹ thuật phần mềm'),
('9480104', 'Hệ thống thông tin'),
('9480106', 'Kỹ thuật máy tính'),
('9480107', 'Trí tuệ nhân tạo'),
('9480111', 'Tin học và Kĩ thuật máy tính'),
('9480201', 'Công nghệ thông tin'),
('9480202', 'An toàn thông tin'),
('9510601', 'Quản lý công nghiệp'),
('9510602', 'Quản lý Năng lượng'),
('9510605', 'Logistics và quản lý chuỗi cung ứng'),
('9520101', 'Cơ kỹ thuật'),
('9520103', 'Kỹ thuật cơ khí'),
('9520114', 'Kỹ thuật cơ điện tử'),
('9520115', 'Kỹ thuật nhiệt'),
('9520116', 'Kỹ thuật cơ khí động lực'),
('9520118', 'Kỹ thuật hệ thống công nghiệp'),
('9520121', 'Kỹ thuật không gian'),
('9520122', 'Kỹ thuật tàu thuỷ'),
('9520130', 'Kỹ thuật ô tô'),
('9520135', 'Kỹ thuật năng lượng'),
('9520137', 'Kỹ thuật in'),
('9520138', 'Kỹ thuật hàng hải'),
('9520201', 'Kỹ thuật điện'),
('9520203', 'Kỹ thuật điện tử'),
('9520204', 'Kỹ thuật rađa - dẫn đường'),
('9520208', 'Kỹ thuật viễn thông'),
('9520209', 'Kỹ thuật mật mã'),
('9520212', 'Kỹ thuật y sinh'),
('9520216', 'Kỹ thuật điều khiển và tự động hóa'),
('9520301', 'Kỹ thuật hoá học'),
('9520301.02', 'Hóa dầu'),
('9520305', 'Kỹ thuật hóa dầu và lọc dầu'),
('9520309', 'Kỹ thuật vật liệu'),
('9520320', 'Kỹ thuật môi trường'),
('9520401', 'Vật lý kỹ thuật'),
('9520402', 'Kỹ thuật hạt nhân'),
('9520501', 'Kỹ thuật địa chất'),
('9520502', 'Kỹ thuật địa vật lý'),
('9520503', 'Kỹ thuật trắc địa - bản đồ'),
('9520602', 'Kỹ thuật thăm dò và khảo sát'),
('9520603', 'Khai thác mỏ'),
('9520604', 'Kỹ thuật dầu khí'),
('9520607', 'Kỹ thuật tuyển khoáng'),
('9540101', 'Công nghệ thực phẩm'),
('9540104', 'Công nghệ sau thu hoạch'),
('9540105', 'Công nghệ chế biến thuỷ sản'),
('9540203', 'Công nghệ vật liệu dệt, may'),
('9540204', 'Công nghệ dệt, may'),
('9549001', 'Kỹ thuật chế biến lâm sản'),
('9580101', 'Kiến trúc'),
('9580105', 'Quy hoạch vùng và đô thị'),
('9580106', 'Quản lý đô thị và công trình'),
('9580201', 'Kỹ thuật xây dựng'),
('9580202', 'Kỹ thuật xây dựng công trình thuỷ'),
('9580203', 'Kỹ thuật xây dựng công trình biển'),
('9580204', 'Kỹ thuật xây dựng công trình ngầm'),
('9580205', 'Kỹ thuật xây dựng công trình giao thông'),
('9580206', 'Kỹ thuật xây dựng công trình đặc biệt'),
('9580210', 'Kỹ thuật cơ sở hạ tầng'),
('9580211', 'Địa kỹ thuật xây dựng'),
('9580212', 'Kỹ thuật tài nguyên nước'),
('9580213', 'Kỹ thuật cấp thoát nước'),
('9580302', 'Quản lý xây dựng'),
('9620103', 'Khoa học đất'),
('9620105', 'Chăn nuôi'),
('9620107', 'Dinh dưỡng và thức ăn chăn nuôi'),
('9620108', 'Di truyền và chọn giống vật nuôi'),
('9620110', 'Khoa học cây trồng'),
('9620111', 'Di truyền và chọn giống cây trồng'),
('9620112', 'Bảo vệ thực vật'),
('9620115', 'Kinh tế nông nghiệp'),
('9620116', 'Phát triển nông thôn'),
('9620125', 'Nông nghiệp hữu cơ'),
('9620205', 'Lâm sinh'),
('9620207', 'Di truyền và chọn giống cây lâm nghiệp'),
('9620208', 'Điều tra và quy hoạch rừng'),
('9620211', 'Quản lý tài nguyên rừng'),
('9620301', 'Nuôi trồng thuỷ sản'),
('9620302', 'Bệnh học thủy sản'),
('9620304', 'Khai thác thuỷ sản'),
('9620305', 'Quản lý thủy sản'),
('9640101', 'Thú y'),
('9640102', 'Bệnh lý học và chữa bệnh vật nuôi'),
('9640104', 'Ký sinh trùng và vi sinh vật học thú y'),
('9640106', 'Sinh sản và bệnh sinh sản gia súc'),
('9640108', 'Dịch tễ học thú y'),
('9720101', 'Khoa học y sinh'),
('9720102', 'Gây mê hồi sức'),
('9720103', 'Hồi sức cấp cứu và chống độc'),
('9720104', 'Ngoại khoa'),
('9720105', 'Sản phụ khoa'),
('9720106', 'Nhi khoa'),
('9720107', 'Nội khoa'),
('9720108', 'Ung thư'),
('9720109', 'Bệnh truyền nhiễm và các bệnh nhiệt đới'),
('9720110', 'Y học dự phòng'),
('9720111', 'Điện quang và y học hạt nhân'),
('9720113', 'Y học cổ truyền'),
('9720115', 'Y học cổ truyền'),
('9720117', 'Dịch tễ học'),
('9720118', 'Dược lý và độc chất'),
('9720119', 'Phẫu thuật tạo hình, tái tạo và thẩm mỹ'),
('9720155', 'Tai - Mũi - Họng'),
('9720157', 'Mắt (Nhãn khoa)'),
('9720158', 'Khoa học thần kinh'),
('9720163', 'Y học dự phòng'),
('9720202', 'Công nghệ dược phẩm và bào chế thuốc'),
('9720203', 'Hóa dược'),
('9720205', 'Dược lý và dược lâm sàng'),
('9720206', 'Dược liệu - Dược học cổ truyền'),
('9720208', 'Hóa sinh dược'),
('9720210', 'Kiểm nghiệm thuốc và độc chất'),
('9720212', 'Tổ chức quản lý dược'),
('9720301', 'Điều dưỡng'),
('9720302', 'Hộ sinh'),
('9720401', 'Dinh dưỡng'),
('9720501', 'Răng - Hàm - Mặt'),
('9720601', 'Kỹ thuật xét nghiệm y học'),
('9720602', 'Kỹ thuật hình ảnh y học'),
('9720603', 'Kỹ thuật phục hồi chức năng'),
('9720701', 'Y tế công cộng'),
('9720801', 'Quản lý Y tế'),
('9720802', 'Quản lý bệnh viện'),
('9729003', 'Y học quân sự'),
('9760101', 'Công tác xã hội'),
('9810101', 'Du lịch'),
('9810302', 'Huấn luyện thể thao'),
('9840103', 'Tổ chức và quản lý vận tải'),
('9840106', 'Khoa học hàng hải'),
('9850101', 'Quản lý tài nguyên và môi trường'),
('9850103', 'Quản lý đất đai'),
('9860101', 'Trinh sát an ninh'),
('9860102', 'Trinh sát cảnh sát'),
('9860103', 'Trinh sát kỹ thuật'),
('9860104', 'Điều tra hình sự'),
('9860107', 'Kỹ thuật Công an nhân dân'),
('9860108', 'Kỹ thuật hình sự'),
('9860109', 'Quản lý nhà nước về an ninh trật tự'),
('9860110', 'Quản lý trật tự an toàn giao thông'),
('9860111', 'Thi hành án hình sự và hỗ trợ tư pháp'),
('9860112', 'Tham mưu, chỉ huy công an nhân dân'),
('9860113', 'Phòng cháy chữa cháy và cứu nạn cứu hộ'),
('9860116', 'Hậu cần công an nhân dân'),
('9860117', 'Tình báo an ninh'),
('9860209', 'Lịch sử nghệ thuật quân sự'),
('9860210', 'Chiến lược quân sự'),
('9860211', 'Chiến lược quốc phòng'),
('9860212', 'Nghệ thuật chiến dịch'),
('9860213', 'Chiến thuật'),
('9860214', 'Biên phòng'),
('9860215', 'Biên phòng'),
('9860216', 'Quản lý biên giới và cửa khẩu'),
('9860217', 'Tình báo quân sự'),
('9860218', 'Hậu cần quân sự'),
('9860220', 'Chỉ huy, quản lý kỹ thuật'),
('9860221', 'Trinh sát quân sự'),
('9900202', 'Biến đổi khí hậu và phát triển bền vững'),
('9900205', 'Di sản học'),
('khac', 'Khác');

-- =============================================
-- Bảng: DM_LoaiChuongTrinhDaoTao (Danh mục Loại chương trình đào tạo)
-- Mô tả: Lưu trữ danh mục loại chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_LoaiChuongTrinhDaoTao (
    Ma INT PRIMARY KEY,
    TenLoaiHinh VARCHAR(500) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_LoaiChuongTrinhDaoTao (Ma, TenLoaiHinh) VALUES
(1, 'Chương trình đào tạo đại học đại trà'),
(2, 'Chương trình chất lượng cao (Thông tư 23)'),
(3, 'Chương trình tiến tiến'),
(4, 'Chương trình kỹ sư chất lượng cao PFIEV'),
(5, 'Chương trình POHE'),
(6, 'Chương trình dự bị đại học'),
(7, 'Chương trình LKĐTNN do cơ sở đào tạo trong nước cấp bằng'),
(9, 'Chương trình LKĐTNN do cơ sở đào tạo nước ngoài cấp bằng'),
(10, 'Chương trình LKĐTNN do cơ sở đào tạo nước ngoài và trong nước cùng cấp bằng'),
(11, 'Chương trình chất lượng cao (do CSĐT tự xác định) cho các trình độ của GDĐH, cao đẳng sư phạm'),
(12, 'Chương trình cao đẳng sư phạm đại trà'),
(13, 'Chương trình đào tạo VLVH'),
(14, 'Chương trình ĐTTX'),
(15, 'Chương trình thạc sĩ định hướng ứng dụng'),
(16, 'Chương trình thạc sĩ định hướng nghiên cứu'),
(17, 'Chương trình tiến sĩ'),
(18, 'Khác');

-- =============================================
-- Bảng: DM_HinhThucDaoTao (Danh mục Hình thức đào tạo)
-- Mô tả: Lưu trữ danh mục hình thức đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_HinhThucDaoTao (
    Ma VARCHAR(10) PRIMARY KEY,
    TenHinhThuc VARCHAR(100) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_HinhThucDaoTao (Ma, TenHinhThuc) VALUES 
('CQ', 'Chính quy'),
('VHVL', 'Vừa làm - Vừa học'),
('DTTX', 'Đào tạo từ xa');

-- =============================================
-- Bảng: DM_LoaiChuongTrinhLienKetDaoTao (Danh mục Loại chương trình liên kết đào tạo)
-- Mô tả: Lưu trữ danh mục loại chương trình liên kết đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_LoaiChuongTrinhLienKetDaoTao (
    Ma INT PRIMARY KEY,
    TenLoai VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_LoaiChuongTrinhLienKetDaoTao (Ma, TenLoai) VALUES
(1, '100% tại Việt Nam'),
(2, 'Tại Việt Nam và tại nước ngoài'),
(3, 'Khác');

-- =============================================
-- Bảng: DM_HocCheDaoTao (Danh mục Học chế đào tạo)
-- Mô tả: Lưu trữ danh mục học chế đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_HocCheDaoTao (
    Ma INT PRIMARY KEY,
    TenHocChe VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_HocCheDaoTao (Ma, TenHocChe) VALUES
(1, 'Niên chế'),
(2, 'Tín chỉ'),
(3, 'Kết hợp tín chỉ và kết quả');

-- =============================================
-- Bảng: DM_QuocTich (Danh mục Quốc tịch)
-- Mô tả: Lưu trữ danh mục quốc tịch
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_QuocTich (
    Ma VARCHAR(10) PRIMARY KEY,
    TenNuoc VARCHAR(100) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_QuocTich (Ma, TenNuoc) VALUES 
('0', 'Khác'),
('004', 'Áp-ga-ni-xtan'),
('008', 'An ba ni'),
('012', 'An giê ri'),
('024', 'Ăng-gô-la'),
('031', 'A-déc-bai-gian'),
('032', 'Ac-hen-ti-na'),
('036', 'Úc'),
('040', 'Áo'),
('048', 'Ba-ranh'),
('050', 'Băng-la-đét'),
('051', 'Ar-mê-nia'),
('056', 'Bỉ'),
('064', 'BuTan'),
('068', 'Bô-li-vi-a'),
('070', 'Booxx-na He-rơ-xe-gô-vin-na'),
('072', 'Bốt-xoa-na'),
('076', 'B-ra-xin'),
('090', 'Quần đảo Sô-lô-môn'),
('096', 'B-ru-nây'),
('100', 'Bun-ga-ri'),
('104', 'My-an-ma'),
('108', 'Bu-run-đi'),
('112', 'Be-lo-rut-xia'),
('116', 'Căm-Pu-Chia'),
('120', 'Can-mơ-run'),
('124', 'Ca-na-đa'),
('140', 'Cộng hòa Trung Phi'),
('144', 'Sri-lan-ka'),
('148', 'Sat'),
('149', 'Nam Phi'),
('152', 'Chi Lê'),
('156', 'CHND Trung Hoa'),
('158', 'Đài Loan'),
('168', 'Cộng hòa Gabon'),
('170', 'Cô-lôm-bi-a'),
('180', 'Cộng hòa Dân chủ Congo'),
('188', 'Cốt-ta-ri-ca'),
('191', 'Croát-ti-a'),
('192', 'Cuba'),
('203', 'Cộng hòa Séc'),
('208', 'Đan Mạch'),
('212', 'Dominica'),
('218', 'Ê-cu-a-đo'),
('222', 'En Xan-va-đo'),
('233', 'Et-to-ni'),
('242', 'Phi-Ghi'),
('246', 'Phần Lan'),
('250', 'Pháp'),
('268', 'Gru-dia'),
('270', 'Dăm-bia'),
('275', 'Pa-le-xtin'),
('276', 'Đức'),
('288', 'Gha-na'),
('296', 'Ki-ri-ba-ti'),
('300', 'Hy Lạp'),
('320', 'Goa-tê-ma-la'),
('324', 'Ghi nê'),
('328', 'Guy-a-na'),
('332', 'Ha-i-ti'),
('340', 'Ôn-đu-rát'),
('344', 'Hồng Công'),
('348', 'Hung-ga-ri'),
('352', 'Ai-xlen'),
('356', 'Ấn Độ'),
('360', 'In-đô-nê-xi-a'),
('364', 'I-ran'),
('368', 'I-rắc'),
('372', 'A-rơ-len'),
('376', 'I-xra-en'),
('380', 'I-ta-li-a'),
('388', 'Gia-mai-ca'),
('392', 'Nhật Bản'),
('398', 'Ka-dắc-xtan'),
('400', 'Giooc-đa-ni'),
('404', 'Kê-nia'),
('408', 'Triều Tiên'),
('410', 'Hàn Quốc'),
('414', 'Cô-oét'),
('417', 'Cư-rơ-gư-dơ-xtan'),
('418', 'CHDCND Lào'),
('422', 'Li Băng'),
('428', 'Latvia'),
('430', 'Li-bê-ri-a'),
('434', 'Libi'),
('438', 'Lit-ten-xten'),
('440', 'Lit-va'),
('442', 'Luc-xem-bua'),
('446', 'Ma Cao'),
('450', 'Ma-đa-gát-xka'),
('454', 'Ma-la0uy'),
('458', 'Ma-lai-xi-a'),
('462', 'Man-đi-vơ'),
('466', 'Ma-li'),
('470', 'Man-ta'),
('480', 'Mau-ri-ti-út'),
('484', 'Mê hi cô'),
('492', 'Ma-na-cô'),
('496', 'Mông Cổ'),
('498', 'Môn-đô-va'),
('499', 'Mông-tê-nê-groo'),
('504', 'Ma Rốc'),
('508', 'Mô-dăm-bich'),
('512', 'Ô man'),
('516', 'Nam-mi-bia'),
('524', 'Nê-Pan'),
('528', 'Hà Lan'),
('548', 'Va-nu-a-tu'),
('554', 'Ni Di Lân'),
('558', 'Ni-ca-ra-goa'),
('562', 'Ni-giê'),
('566', 'Ni-giê-ri-a'),
('578', 'Na Uy'),
('583', 'Mi-cờ-rô-nê-xia-a'),
('584', 'Quần đảo Ma-rơ-san'),
('586', 'Pa-Ki-xtan'),
('591', 'Pa-na-ma'),
('598', 'Pa-pua Niu Ghi - nê'),
('600', 'Pa-ra-goay'),
('604', 'Pê - ru'),
('608', 'Phi-li-pin'),
('616', 'Ba Lan'),
('620', 'Bồ Đào Nha'),
('626', 'Đông-ti-mo'),
('630', 'Pu-ec-to Ri-cô'),
('634', 'Quatar'),
('642', 'Ru-ma-no'),
('643', 'Liên Bang Nga'),
('646', 'Ruanđa'),
('682', 'Ả rập Xê út'),
('686', 'Xê nê gan'),
('688', 'Sec-bi-a'),
('694', 'Xi-ê-a Lê- ôn'),
('702', 'Xin-ga-po'),
('703', 'Slô-vac-ki-a'),
('704', 'Việt Nam'),
('705', 'Slô-ven-ni-a'),
('706', 'Sô-ma-li'),
('716', 'Dim-ba-buê'),
('724', 'Tây Ban Nha'),
('728', 'Nam Xu-đăng'),
('736', 'Xu-đăng'),
('752', 'Thụy Điển'),
('756', 'Thụy Sỹ'),
('760', 'Si-ri-a'),
('762', 'Tat-gi-ki-xtan'),
('764', 'Thái Lan'),
('768', 'To-go'),
('776', 'Tôn-ga'),
('784', 'Các Tiểu vương quốc Ả Rập Thống Nhất'),
('788', 'Tuy-ni-di'),
('792', 'Thổ Nhĩ Kỳ'),
('795', 'Turkmênistan'),
('798', 'Tu-va-lu'),
('800', 'U-gan-da'),
('804', 'U-krai-na'),
('807', 'Ma-xê-đô-ni-a'),
('818', 'Ai cập'),
('826', 'Vương Quốc Anh'),
('834', 'Tan-da-nia'),
('840', 'Mỹ'),
('854', 'Buốc-ki-na-pha-xô'),
('858', 'U-ru-goay'),
('860', 'U-dơ-bê-ki-xtan'),
('862', 'Vê-nê-xu-ê-la'),
('882', 'Tây Sa-moa'),
('887', 'Y-ê-men'),
('894', 'Gam-bi-a');

-- =============================================
-- Bảng: DM_TrinhDoDaoTao (Danh mục Trình độ đào tạo)
-- Mô tả: Lưu trữ danh mục trình độ đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_TrinhDoDaoTao (
    Ma INT PRIMARY KEY,
    TenTrinhDo VARCHAR(50) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_TrinhDoDaoTao (Ma, TenTrinhDo) VALUES 
(1, 'Sơ cấp I'),
(8, 'Sơ cấp II'),
(9, 'Sơ cấp III'),
(2, 'Trung cấp'),
(3, 'Cao đẳng'),
(4, 'Đại học'),
(5, 'Thạc sĩ'),
(6, 'Tiến sĩ'),
(7, 'Tiến sĩ khoa học');

-- =============================================
-- Bảng: DM_DonViCapBang (Danh mục Đơn vị cấp bằng)
-- Mô tả: Lưu trữ danh mục đơn vị cấp bằng
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_DonViCapBang (
    Ma INT PRIMARY KEY,
    TenDonVi VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_DonViCapBang (Ma, TenDonVi) VALUES
(1, 'CS nước ngoài cấp'),
(2, 'CS Việt Nam cấp'),
(3, 'Cấp 2 bằng');

-- =============================================
-- Bảng: DM_TrangThaiChuongTrinhDaoTao (Danh mục Trạng thái chương trình đào tạo)
-- Mô tả: Lưu trữ danh mục trạng thái chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_TrangThaiChuongTrinhDaoTao (
    Ma INT PRIMARY KEY,
    TenTrangThai VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_TrangThaiChuongTrinhDaoTao (Ma, TenTrangThai) VALUES
(1, 'Đang tuyển sinh và đào tạo'),
(2, 'Dừng tuyển sinh (vẫn đang đào tạo)'),
(3, 'Chương trình mới phê duyệt chưa thực hiện tuyển sinh'),
(4, 'Khác'),
(5, 'Dừng tuyển sinh và đào tạo');

-- =============================================
-- Bảng: DM_LoaiQuyetDinhCTDT (Danh mục Loại quyết định CTĐT)
-- Mô tả: Lưu trữ danh mục loại quyết định chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_LoaiQuyetDinhCTDT (
    Ma VARCHAR(2) PRIMARY KEY,
    TenQuyetDinh VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_LoaiQuyetDinhCTDT (Ma, TenQuyetDinh) VALUES
('01', 'Phê duyệt cấp phép chương trình'),
('02', 'Cho phép đào tạo từ xa'),
('03', 'Cho phép đào tạo liên thông');

-- =============================================
-- Bảng: DM_ToChucKiemDinh (Danh mục Tổ chức kiểm định)
-- Mô tả: Lưu trữ danh mục tổ chức kiểm định
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_ToChucKiemDinh (
    Ma VARCHAR(50) PRIMARY KEY,
    TenToChuc VARCHAR(500) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_ToChucKiemDinh (Ma, TenToChuc) VALUES
('VNU-CEA', 'Trung tâm Kiểm định chất lượng giáo dục - Đại học Quốc gia Hà Nội'),
('VNU-HCM CEA', 'Trung tâm Kiểm định chất lượng giáo dục - Đại học Quốc gia thành phố Hồ Chí Minh'),
('CEA-UD', 'Trung tâm Kiểm định chất lượng giáo dục - Đại học Đà Nẵng'),
('CEA-AVU&C', 'Trung tâm Kiểm định chất lượng giáo dục trực thuộc Hiệp hội các trường đại học, cao đẳng Việt Nam'),
('VU-CEA', 'Trung tâm Kiểm định chất lượng giáo dục - Trường Đại học Vinh'),
('CEA-SAIGON', 'Trung tâm Kiểm định chất lượng giáo dục Sài Gòn'),
('CEA-THANGLONG', 'Trung tâm Kiểm định chất lượng giáo dục Thăng Long'),
('AUN-QA', 'ASEAN University Network - Quality Assurance (Mạng lưới Đảm bảo chất lượng các trường đại học ASEAN)'),
('CTI', 'Commission des Titres d''Ingénieur (Uỷ ban Văn bằng Kỹ sư Pháp)'),
('ABET', 'Accreditation Board for Engineering and Technology (Hội đồng Kiểm định Kỹ thuật và Công nghệ, Hoa Kỳ)'),
('ACBSP', 'Accreditation Council for Business Schools and Programs (Hội đồng Kiểm định các trường và chương trình đào tạo về kinh doanh, Hoa Kỳ)'),
('FIBAA', 'Foundation for International Business Administration Accreditation (Quỹ Kiểm định các chương trình quản trị kinh doanh quốc tế)'),
('AMBA', 'Association of MBAs (Hiệp hội MBA)'),
('IACBE', 'International Accreditation Council for Business Education (Hội đồng kiểm định quốc tế các trường đại học đào tạo ngành Kinh doanh)'),
('ENAEE', 'European Network for Accreditation of Engineering Education (Mạng lưới kiểm định đào tạo kỹ thuật của châu Âu)'),
('HCERES', 'Hội đồng cấp cao về đánh giá nghiên cứu và giáo dục đại học Pháp'),
('ASIIN', 'Tổ chức kiềm định các chương trình đào tạo khối ngành kỹ thuật, công nghệ thông tin, khoa học tự nhiên và toán học.'),
('AACSB', 'Hiệp hội phát triển giảng dạy kinh doanh bậc đại học (Association to Advance Collegiate Schools of Business)'),
('AAQ', 'Tổ chức Kiểm định và Đảm bảo chất lượng Thụy Sĩ (Swiss Agency for Accreditation and Quality Assurance)'),
('ACQUIN', 'Viện Đảm bảo chất lượng, Kiểm định và Cấp chứng nhận chất lượng (Accreditation, Certification and Quality Assurance Institute)'),
('ZEvA', 'Tổ chức Kiểm định và Đánh giá trung ương (Central Evaluation and Accreditation Agency)'),
('TEQSA', 'Cơ quan Tiêu chuẩn và Chất lượng Giáo dục Đại học Australia (The Tertiary Education Quality and Standards Agency)');

-- =============================================
-- Bảng: DM_KetQuaKiemDinh (Danh mục Kết quả kiểm định)
-- Mô tả: Lưu trữ danh mục kết quả kiểm định
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_KetQuaKiemDinh (
    Ma VARCHAR(2) PRIMARY KEY,
    TenKetQua VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_KetQuaKiemDinh (Ma, TenKetQua) VALUES
('01', 'Đạt'),
('02', 'Đạt có điều kiện'),
('03', 'Chưa kiểm định');

-- =============================================
-- Bảng: DM_NgoaiNgu (Danh mục Ngoại ngữ)
-- Mô tả: Lưu trữ danh mục ngoại ngữ
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_NgoaiNgu (
    Ma VARCHAR(10) PRIMARY KEY,
    TenNgoaiNgu VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_NgoaiNgu (Ma, TenNgoaiNgu) VALUES
('en', 'Tiếng Anh'),
('de', 'Tiếng Đức'),
('fr', 'Tiếng Pháp'),
('jp', 'Tiếng Nhật'),
('cn', 'Tiếng Trung Quốc'),
('ru', 'Tiếng Nga'),
('kr', 'Tiếng Hàn Quốc'),
('vn', 'Tiếng Việt'),
('nnk', 'Ngoại ngữ khác');

-- =============================================
-- Bảng: DM_KhungNangLucNgoaiNgu (Danh mục Khung năng lực ngoại ngữ)
-- Mô tả: Lưu trữ danh mục khung năng lực ngoại ngữ 6 bậc
-- PostgreSQL Version
-- =============================================

CREATE TABLE DM_KhungNangLucNgoaiNgu (
    Ma INT PRIMARY KEY,
    TenBac VARCHAR(200) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NULL
);

INSERT INTO DM_KhungNangLucNgoaiNgu (Ma, TenBac) VALUES
(1, 'Bậc 1'),
(2, 'Bậc 2'),
(3, 'Bậc 3'),
(4, 'Bậc 4'),
(5, 'Bậc 5'),
(6, 'Bậc 6');



-- ============================================================================

-- Module tables

-- ============================================================================



-- =============================================
-- Bảng: ChuongTrinhDaoTao (Chương trình đào tạo)
-- Mô tả: Lưu trữ thông tin chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE ChuongTrinhDaoTao (
    ID SERIAL PRIMARY KEY,
    MaNganhDaoTao VARCHAR(20) NOT NULL,
    MaChuongTrinhDaoTao VARCHAR(50) NOT NULL,
    TenChuongTrinh VARCHAR(500) NOT NULL,
    TenChuongTrinhTiengAnh VARCHAR(500) NULL,
    NamBatDauTuyenSinh INT NOT NULL,
    TenCoSoDaoTaoNuocNgoai VARCHAR(500) NULL,
    MaLoaiChuongTrinhDaoTao INT NOT NULL,
    MaHinhThucDaoTao VARCHAR(10) NOT NULL,
    MaLoaiChuongTrinhLienKetDaoTao INT NULL,
    DiaDiemDaoTao VARCHAR(500) NULL,
    MaHocCheDaoTao INT NOT NULL,
    MaQuocGiaTruSoChinh VARCHAR(10) NULL,
    NgayBanHanhChuanDauRa DATE NOT NULL,
    MaTrinhDoDaoTao INT NOT NULL,
    ThoiGianDaoTaoChuan INT NOT NULL,
    ChuanDauRa TEXT NULL,
    MaDonViCapBang INT NULL,
    CacLoaiChungChiChapThuan VARCHAR(500) NULL,
    DonViThucHienChuongTrinh VARCHAR(500) NULL,
    MaTrangThaiChuongTrinh INT NULL,
    ChuanDauRaNgoaiNgu TEXT NULL,
    ChuanDauRaTinHoc TEXT NULL,
    HocPhiTaiVietNam DECIMAL(18,0) NULL,
    HocPhiTaiNuocNgoai DECIMAL(18,0) NULL,
    
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsDeleted BOOLEAN NOT NULL DEFAULT FALSE,
    DeletedAt TIMESTAMPTZ NULL,
    
    CONSTRAINT FK_CTDT_NganhDaoTao FOREIGN KEY (MaNganhDaoTao) 
        REFERENCES DM_NganhDaoTao(Ma),
    CONSTRAINT FK_CTDT_LoaiCTDT FOREIGN KEY (MaLoaiChuongTrinhDaoTao) 
        REFERENCES DM_LoaiChuongTrinhDaoTao(Ma),
    CONSTRAINT FK_CTDT_HinhThucDaoTao FOREIGN KEY (MaHinhThucDaoTao) 
        REFERENCES DM_HinhThucDaoTao(Ma),
    CONSTRAINT FK_CTDT_LoaiLienKet FOREIGN KEY (MaLoaiChuongTrinhLienKetDaoTao) 
        REFERENCES DM_LoaiChuongTrinhLienKetDaoTao(Ma),
    CONSTRAINT FK_CTDT_HocCheDaoTao FOREIGN KEY (MaHocCheDaoTao) 
        REFERENCES DM_HocCheDaoTao(Ma),
    CONSTRAINT FK_CTDT_QuocGia FOREIGN KEY (MaQuocGiaTruSoChinh) 
        REFERENCES DM_QuocTich(Ma),
    CONSTRAINT FK_CTDT_TrinhDoDaoTao FOREIGN KEY (MaTrinhDoDaoTao) 
        REFERENCES DM_TrinhDoDaoTao(Ma),
    CONSTRAINT FK_CTDT_DonViCapBang FOREIGN KEY (MaDonViCapBang) 
        REFERENCES DM_DonViCapBang(Ma),
    CONSTRAINT FK_CTDT_TrangThai FOREIGN KEY (MaTrangThaiChuongTrinh) 
        REFERENCES DM_TrangThaiChuongTrinhDaoTao(Ma),
        
    CONSTRAINT UQ_CTDT_MaChuongTrinh UNIQUE (MaChuongTrinhDaoTao)
);

-- Indexes
CREATE INDEX IX_CTDT_MaNganhDaoTao ON ChuongTrinhDaoTao(MaNganhDaoTao);
CREATE INDEX IX_CTDT_MaChuongTrinhDaoTao ON ChuongTrinhDaoTao(MaChuongTrinhDaoTao);
CREATE INDEX IX_CTDT_TenChuongTrinh ON ChuongTrinhDaoTao(TenChuongTrinh);
CREATE INDEX IX_CTDT_NamBatDauTuyenSinh ON ChuongTrinhDaoTao(NamBatDauTuyenSinh);
CREATE INDEX IX_CTDT_MaTrinhDoDaoTao ON ChuongTrinhDaoTao(MaTrinhDoDaoTao);
CREATE INDEX IX_CTDT_MaTrangThaiChuongTrinh ON ChuongTrinhDaoTao(MaTrangThaiChuongTrinh);

-- =============================================
-- Bảng: NamApDung (Năm áp dụng chương trình đào tạo)
-- Mô tả: Lưu trữ thông tin năm áp dụng của chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE NamApDung (
    ID SERIAL PRIMARY KEY,
    ChuongTrinhDaoTaoID INT NOT NULL,
    MaChuongTrinhNamApDung VARCHAR(50) NOT NULL,
    SoTinChiToiThieuTotNghiep INT NULL,
    TongHocPhiToanKhoa DECIMAL(18,0) NULL,
    NamApDung INT NOT NULL,
    ChiTieuTuyenSinhHangNam INT NULL,
    
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsDeleted BOOLEAN NOT NULL DEFAULT FALSE,
    DeletedAt TIMESTAMPTZ NULL,
    
    CONSTRAINT FK_NAD_CTDT FOREIGN KEY (ChuongTrinhDaoTaoID) 
        REFERENCES ChuongTrinhDaoTao(ID),
        
    CONSTRAINT UQ_NAD_MaChuongTrinh UNIQUE (MaChuongTrinhNamApDung),
    CONSTRAINT UQ_NAD_CTDTNam UNIQUE (ChuongTrinhDaoTaoID, NamApDung)
);

-- Indexes
CREATE INDEX IX_NAD_ChuongTrinhDaoTaoID ON NamApDung(ChuongTrinhDaoTaoID);
CREATE INDEX IX_NAD_NamApDung ON NamApDung(NamApDung);
CREATE INDEX IX_NAD_MaChuongTrinhNamApDung ON NamApDung(MaChuongTrinhNamApDung);

ALTER TABLE NamApDung 
    ADD CONSTRAINT CK_NAD_SoTinChi CHECK (SoTinChiToiThieuTotNghiep >= 0);
ALTER TABLE NamApDung 
    ADD CONSTRAINT CK_NAD_ChiTieu CHECK (ChiTieuTuyenSinhHangNam >= 0);

-- =============================================
-- Bảng: QuyetDinhCapPhep (Quyết định cấp phép chương trình)
-- Mô tả: Lưu trữ thông tin quyết định cấp phép chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE QuyetDinhCapPhep (
    ID SERIAL PRIMARY KEY,
    ChuongTrinhDaoTaoID INT NOT NULL,
    MaLoaiQuyetDinh VARCHAR(2) NOT NULL,
    SoQuyetDinh VARCHAR(100) NULL,
    NgayBanHanhQuyetDinh DATE NULL,
    MaHinhThucDaoTao VARCHAR(10) NOT NULL,
    
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsDeleted BOOLEAN NOT NULL DEFAULT FALSE,
    DeletedAt TIMESTAMPTZ NULL,
    
    CONSTRAINT FK_QDCP_CTDT FOREIGN KEY (ChuongTrinhDaoTaoID) 
        REFERENCES ChuongTrinhDaoTao(ID),
    CONSTRAINT FK_QDCP_LoaiQuyetDinh FOREIGN KEY (MaLoaiQuyetDinh) 
        REFERENCES DM_LoaiQuyetDinhCTDT(Ma),
    CONSTRAINT FK_QDCP_HinhThucDaoTao FOREIGN KEY (MaHinhThucDaoTao) 
        REFERENCES DM_HinhThucDaoTao(Ma)
);

-- Indexes
CREATE INDEX IX_QDCP_ChuongTrinhDaoTaoID ON QuyetDinhCapPhep(ChuongTrinhDaoTaoID);
CREATE INDEX IX_QDCP_MaLoaiQuyetDinh ON QuyetDinhCapPhep(MaLoaiQuyetDinh);
CREATE INDEX IX_QDCP_NgayBanHanhQuyetDinh ON QuyetDinhCapPhep(NgayBanHanhQuyetDinh);

-- =============================================
-- Bảng: ThongTinKiemDinh (Thông tin kiểm định chương trình)
-- Mô tả: Lưu trữ thông tin kiểm định của chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE ThongTinKiemDinh_CTDT (
    ID SERIAL PRIMARY KEY,
    ChuongTrinhDaoTaoID INT NOT NULL,
    MaToChucKiemDinh VARCHAR(50) NOT NULL,
    MaKetQuaKiemDinh VARCHAR(2) NOT NULL,
    SoQuyetDinh VARCHAR(100) NULL,
    NgayCapChungNhanKiemDinh DATE NULL,
    ThoiHanKiemDinh DATE NULL,
    
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsDeleted BOOLEAN NOT NULL DEFAULT FALSE,
    DeletedAt TIMESTAMPTZ NULL,
    
    CONSTRAINT FK_TTKD_CTDT_ChuongTrinhDaoTao FOREIGN KEY (ChuongTrinhDaoTaoID) 
        REFERENCES ChuongTrinhDaoTao(ID),
    CONSTRAINT FK_TTKD_CTDT_ToChucKiemDinh FOREIGN KEY (MaToChucKiemDinh) 
        REFERENCES DM_ToChucKiemDinh(Ma),
    CONSTRAINT FK_TTKD_CTDT_KetQuaKiemDinh FOREIGN KEY (MaKetQuaKiemDinh) 
        REFERENCES DM_KetQuaKiemDinh(Ma)
);

-- Indexes
CREATE INDEX IX_TTKD_CTDT_ChuongTrinhDaoTaoID ON ThongTinKiemDinh_CTDT(ChuongTrinhDaoTaoID);
CREATE INDEX IX_TTKD_CTDT_MaToChucKiemDinh ON ThongTinKiemDinh_CTDT(MaToChucKiemDinh);
CREATE INDEX IX_TTKD_CTDT_MaKetQuaKiemDinh ON ThongTinKiemDinh_CTDT(MaKetQuaKiemDinh);
CREATE INDEX IX_TTKD_CTDT_ThoiHanKiemDinh ON ThongTinKiemDinh_CTDT(ThoiHanKiemDinh);

-- =============================================
-- Bảng: GiaHan (Gia hạn chương trình đào tạo)
-- Mô tả: Lưu trữ thông tin gia hạn chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE GiaHan (
    ID SERIAL PRIMARY KEY,
    ChuongTrinhDaoTaoID INT NOT NULL,
    SoQuyetDinhGiaHan VARCHAR(100) NOT NULL,
    NgayBanHanhVanBanGiaHan DATE NOT NULL,
    GiaHanLanThu INT NULL,
    
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsDeleted BOOLEAN NOT NULL DEFAULT FALSE,
    DeletedAt TIMESTAMPTZ NULL,
    
    CONSTRAINT FK_GH_CTDT FOREIGN KEY (ChuongTrinhDaoTaoID) 
        REFERENCES ChuongTrinhDaoTao(ID)
);

-- Indexes
CREATE INDEX IX_GH_ChuongTrinhDaoTaoID ON GiaHan(ChuongTrinhDaoTaoID);
CREATE INDEX IX_GH_NgayBanHanhVanBanGiaHan ON GiaHan(NgayBanHanhVanBanGiaHan);
CREATE INDEX IX_GH_GiaHanLanThu ON GiaHan(GiaHanLanThu);

ALTER TABLE GiaHan 
    ADD CONSTRAINT CK_GH_GiaHanLanThu CHECK (GiaHanLanThu >= 1);

-- =============================================
-- Bảng: NgonNguGiangDay (Ngôn ngữ giảng dạy)
-- Mô tả: Lưu trữ thông tin ngôn ngữ giảng dạy của chương trình đào tạo
-- PostgreSQL Version
-- =============================================

CREATE TABLE NgonNguGiangDay (
    ID SERIAL PRIMARY KEY,
    ChuongTrinhDaoTaoID INT NOT NULL,
    MaNgonNguGiangDay VARCHAR(10) NOT NULL,
    MaTrinhDoNgonNguDauVao INT NULL,
    
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IsDeleted BOOLEAN NOT NULL DEFAULT FALSE,
    DeletedAt TIMESTAMPTZ NULL,
    
    CONSTRAINT FK_NNGD_CTDT FOREIGN KEY (ChuongTrinhDaoTaoID) 
        REFERENCES ChuongTrinhDaoTao(ID),
    CONSTRAINT FK_NNGD_NgoaiNgu FOREIGN KEY (MaNgonNguGiangDay) 
        REFERENCES DM_NgoaiNgu(Ma),
    CONSTRAINT FK_NNGD_TrinhDoNN FOREIGN KEY (MaTrinhDoNgonNguDauVao) 
        REFERENCES DM_KhungNangLucNgoaiNgu(Ma),
        
    CONSTRAINT UQ_NNGD_CTDTNgonNgu UNIQUE (ChuongTrinhDaoTaoID, MaNgonNguGiangDay)
);

-- Indexes
CREATE INDEX IX_NNGD_ChuongTrinhDaoTaoID ON NgonNguGiangDay(ChuongTrinhDaoTaoID);
CREATE INDEX IX_NNGD_MaNgonNguGiangDay ON NgonNguGiangDay(MaNgonNguGiangDay);



CREATE OR REPLACE FUNCTION trg_set_updated_at()

RETURNS trigger LANGUAGE plpgsql AS $$

BEGIN

    NEW.UpdatedAt := CURRENT_TIMESTAMP;

    RETURN NEW;

END;

$$;

CREATE TRIGGER trg_ChuongTrinhDaoTao_updated BEFORE UPDATE ON ChuongTrinhDaoTao FOR EACH ROW EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER trg_NamApDung_updated BEFORE UPDATE ON NamApDung FOR EACH ROW EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER trg_QuyetDinhCapPhep_updated BEFORE UPDATE ON QuyetDinhCapPhep FOR EACH ROW EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER trg_ThongTinKiemDinh_updated BEFORE UPDATE ON ThongTinKiemDinh_CTDT FOR EACH ROW EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER trg_GiaHan_updated BEFORE UPDATE ON GiaHan FOR EACH ROW EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER trg_NgonNguGiangDay_updated BEFORE UPDATE ON NgonNguGiangDay FOR EACH ROW EXECUTE FUNCTION trg_set_updated_at();



-- ============================================================================

-- Import, update, and soft-delete operations

-- ============================================================================



-- =============================================
-- Function: FN_Import_ChuongTrinhDaoTao
-- Mô tả: Import / upsert Chương trình đào tạo
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Import_ChuongTrinhDaoTao(
    p_MaNganhDaoTao VARCHAR(20),
    p_MaChuongTrinhDaoTao VARCHAR(50),
    p_TenChuongTrinh VARCHAR(500),
    p_NamBatDauTuyenSinh INT,
    p_MaLoaiChuongTrinhDaoTao INT,
    p_MaHinhThucDaoTao VARCHAR(10),
    p_MaHocCheDaoTao INT,
    p_NgayBanHanhChuanDauRa VARCHAR(10),
    p_MaTrinhDoDaoTao INT,
    p_ThoiGianDaoTaoChuan INT,
    p_TenChuongTrinhTiengAnh VARCHAR(500) DEFAULT NULL,
    p_TenCoSoDaoTaoNuocNgoai VARCHAR(500) DEFAULT NULL,
    p_MaLoaiChuongTrinhLienKetDaoTao INT DEFAULT NULL,
    p_DiaDiemDaoTao VARCHAR(500) DEFAULT NULL,
    p_MaQuocGiaTruSoChinh VARCHAR(10) DEFAULT NULL,
    p_ChuanDauRa TEXT DEFAULT NULL,
    p_MaDonViCapBang INT DEFAULT NULL,
    p_CacLoaiChungChiChapThuan VARCHAR(500) DEFAULT NULL,
    p_DonViThucHienChuongTrinh VARCHAR(500) DEFAULT NULL,
    p_MaTrangThaiChuongTrinh INT DEFAULT NULL,
    p_ChuanDauRaNgoaiNgu TEXT DEFAULT NULL,
    p_ChuanDauRaTinHoc TEXT DEFAULT NULL,
    p_HocPhiTaiVietNam NUMERIC DEFAULT NULL,
    p_HocPhiTaiNuocNgoai NUMERIC DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE
    v_ID INT;
    v_NgayBanHanh DATE;
    v_Result VARCHAR(100);
BEGIN
    IF p_MaNganhDaoTao IS NULL OR TRIM(p_MaNganhDaoTao) = '' THEN
        RETURN QUERY SELECT 'ERROR|MaNganhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_MaChuongTrinhDaoTao IS NULL OR TRIM(p_MaChuongTrinhDaoTao) = '' THEN
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_TenChuongTrinh IS NULL OR TRIM(p_TenChuongTrinh) = '' THEN
        RETURN QUERY SELECT 'ERROR|TenChuongTrinh|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_NamBatDauTuyenSinh IS NULL THEN
        RETURN QUERY SELECT 'ERROR|NamBatDauTuyenSinh|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_MaLoaiChuongTrinhDaoTao IS NULL THEN
        RETURN QUERY SELECT 'ERROR|MaLoaiChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_MaHinhThucDaoTao IS NULL OR TRIM(p_MaHinhThucDaoTao) = '' THEN
        RETURN QUERY SELECT 'ERROR|MaHinhThucDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_MaHocCheDaoTao IS NULL THEN
        RETURN QUERY SELECT 'ERROR|MaHocCheDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_NgayBanHanhChuanDauRa IS NULL OR TRIM(p_NgayBanHanhChuanDauRa) = '' THEN
        RETURN QUERY SELECT 'ERROR|NgayBanHanhChuanDauRa|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_MaTrinhDoDaoTao IS NULL THEN
        RETURN QUERY SELECT 'ERROR|MaTrinhDoDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_ThoiGianDaoTaoChuan IS NULL THEN
        RETURN QUERY SELECT 'ERROR|ThoiGianDaoTaoChuan|bắt buộc nhập'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    -- FK checks (basic existence checks)
    IF NOT EXISTS (SELECT 1 FROM DM_NganhDaoTao WHERE Ma = p_MaNganhDaoTao) THEN
        RETURN QUERY SELECT ('ERROR|MaNganhDaoTao|không tìm thấy trong DM: ' || p_MaNganhDaoTao)::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM DM_LoaiChuongTrinhDaoTao WHERE Ma = p_MaLoaiChuongTrinhDaoTao) THEN
        RETURN QUERY SELECT ('ERROR|MaLoaiChuongTrinhDaoTao|không tìm thấy trong DM: ' || p_MaLoaiChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    BEGIN
        v_NgayBanHanh := TO_DATE(p_NgayBanHanhChuanDauRa, 'DD/MM/YYYY');
    EXCEPTION WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|NgayBanHanhChuanDauRa|Sai định dạng ngày: ' || p_NgayBanHanhChuanDauRa)::VARCHAR(1000), NULL::INT;
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM ChuongTrinhDaoTao WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao) THEN
        UPDATE ChuongTrinhDaoTao SET
            MaNganhDaoTao = p_MaNganhDaoTao,
            TenChuongTrinh = p_TenChuongTrinh,
            TenChuongTrinhTiengAnh = p_TenChuongTrinhTiengAnh,
            NamBatDauTuyenSinh = p_NamBatDauTuyenSinh,
            TenCoSoDaoTaoNuocNgoai = p_TenCoSoDaoTaoNuocNgoai,
            MaLoaiChuongTrinhDaoTao = p_MaLoaiChuongTrinhDaoTao,
            MaHinhThucDaoTao = p_MaHinhThucDaoTao,
            MaLoaiChuongTrinhLienKetDaoTao = p_MaLoaiChuongTrinhLienKetDaoTao,
            DiaDiemDaoTao = p_DiaDiemDaoTao,
            MaHocCheDaoTao = p_MaHocCheDaoTao,
            MaQuocGiaTruSoChinh = p_MaQuocGiaTruSoChinh,
            NgayBanHanhChuanDauRa = v_NgayBanHanh,
            MaTrinhDoDaoTao = p_MaTrinhDoDaoTao,
            ThoiGianDaoTaoChuan = p_ThoiGianDaoTaoChuan,
            ChuanDauRa = p_ChuanDauRa,
            MaDonViCapBang = p_MaDonViCapBang,
            CacLoaiChungChiChapThuan = p_CacLoaiChungChiChapThuan,
            DonViThucHienChuongTrinh = p_DonViThucHienChuongTrinh,
            MaTrangThaiChuongTrinh = p_MaTrangThaiChuongTrinh,
            ChuanDauRaNgoaiNgu = p_ChuanDauRaNgoaiNgu,
            ChuanDauRaTinHoc = p_ChuanDauRaTinHoc,
            HocPhiTaiVietNam = p_HocPhiTaiVietNam,
            HocPhiTaiNuocNgoai = p_HocPhiTaiNuocNgoai,
            UpdatedAt = CURRENT_TIMESTAMP
        WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
        SELECT ChuongTrinhDaoTao.ID INTO v_ID FROM ChuongTrinhDaoTao WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
        v_Result := 'UPDATED';
    ELSE
        INSERT INTO ChuongTrinhDaoTao (
            MaNganhDaoTao, MaChuongTrinhDaoTao, TenChuongTrinh, TenChuongTrinhTiengAnh,
            NamBatDauTuyenSinh, TenCoSoDaoTaoNuocNgoai, MaLoaiChuongTrinhDaoTao, MaHinhThucDaoTao,
            MaLoaiChuongTrinhLienKetDaoTao, DiaDiemDaoTao, MaHocCheDaoTao, MaQuocGiaTruSoChinh,
            NgayBanHanhChuanDauRa, MaTrinhDoDaoTao, ThoiGianDaoTaoChuan, ChuanDauRa,
            MaDonViCapBang, CacLoaiChungChiChapThuan, DonViThucHienChuongTrinh, MaTrangThaiChuongTrinh,
            ChuanDauRaNgoaiNgu, ChuanDauRaTinHoc, HocPhiTaiVietNam, HocPhiTaiNuocNgoai
        ) VALUES (
            p_MaNganhDaoTao, p_MaChuongTrinhDaoTao, p_TenChuongTrinh, p_TenChuongTrinhTiengAnh,
            p_NamBatDauTuyenSinh, p_TenCoSoDaoTaoNuocNgoai, p_MaLoaiChuongTrinhDaoTao, p_MaHinhThucDaoTao,
            p_MaLoaiChuongTrinhLienKetDaoTao, p_DiaDiemDaoTao, p_MaHocCheDaoTao, p_MaQuocGiaTruSoChinh,
            v_NgayBanHanh, p_MaTrinhDoDaoTao, p_ThoiGianDaoTaoChuan, p_ChuanDauRa,
            p_MaDonViCapBang, p_CacLoaiChungChiChapThuan, p_DonViThucHienChuongTrinh, p_MaTrangThaiChuongTrinh,
            p_ChuanDauRaNgoaiNgu, p_ChuanDauRaTinHoc, p_HocPhiTaiVietNam, p_HocPhiTaiNuocNgoai
        ) RETURNING ID INTO v_ID;
        v_Result := 'INSERTED';
    END IF;

    RETURN QUERY SELECT v_Result, v_ID;
EXCEPTION
    WHEN unique_violation THEN
        RETURN QUERY SELECT ('ERROR|unique_violation|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN foreign_key_violation THEN
        RETURN QUERY SELECT ('ERROR|foreign_key|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|system|' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Import_NamApDung
-- Mô tả: Import / upsert năm áp dụng cho chương trình đào tạo
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Import_NamApDung(
    p_TenChuongTrinhDaoTao VARCHAR(500),
    p_MaChuongTrinhDaoTao VARCHAR(50),
    p_MaChuongTrinhNamApDung VARCHAR(50),
    p_NamApDung INT,
    p_SoTinChiToiThieuTotNghiep INT DEFAULT NULL,
    p_TongHocPhiToanKhoa NUMERIC DEFAULT NULL,
    p_ChiTieuTuyenSinhHangNam INT DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE 
    v_ID INT; 
    v_Result VARCHAR(100);
    v_ChuongTrinhDaoTaoID INT;
    v_TenChuongTrinh VARCHAR(500);
BEGIN
    IF p_TenChuongTrinhDaoTao IS NULL OR TRIM(p_TenChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|TenChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;
    
    IF p_MaChuongTrinhDaoTao IS NULL OR TRIM(p_MaChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;
    
    IF p_MaChuongTrinhNamApDung IS NULL OR TRIM(p_MaChuongTrinhNamApDung) = '' THEN
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhNamApDung|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN;
    END IF;
    
    IF p_NamApDung IS NULL THEN 
        RETURN QUERY SELECT 'ERROR|NamApDung|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    SELECT ctdt.ID, ctdt.TenChuongTrinh INTO v_ChuongTrinhDaoTaoID, v_TenChuongTrinh
    FROM ChuongTrinhDaoTao ctdt 
    WHERE ctdt.MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
    
    IF v_ChuongTrinhDaoTaoID IS NULL THEN
        RETURN QUERY SELECT ('ERROR|MaChuongTrinhDaoTao|không tìm thấy: ' || p_MaChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; 
        RETURN;
    END IF;

    IF v_TenChuongTrinh <> p_TenChuongTrinhDaoTao THEN
         RETURN QUERY SELECT ('ERROR|TenChuongTrinhDaoTao|Tên chương trình không khớp với mã: ' || p_MaChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; 
         RETURN;
    END IF;

    IF EXISTS (SELECT 1 FROM NamApDung WHERE MaChuongTrinhNamApDung = p_MaChuongTrinhNamApDung) THEN
        UPDATE NamApDung SET
            ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID,
            SoTinChiToiThieuTotNghiep = p_SoTinChiToiThieuTotNghiep,
            TongHocPhiToanKhoa = p_TongHocPhiToanKhoa,
            NamApDung = p_NamApDung,
            ChiTieuTuyenSinhHangNam = p_ChiTieuTuyenSinhHangNam,
            UpdatedAt = CURRENT_TIMESTAMP
        WHERE MaChuongTrinhNamApDung = p_MaChuongTrinhNamApDung;
        SELECT nad.ID INTO v_ID FROM NamApDung nad WHERE nad.MaChuongTrinhNamApDung = p_MaChuongTrinhNamApDung;
        v_Result := 'UPDATED';
    ELSIF EXISTS (SELECT 1 FROM NamApDung WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND NamApDung = p_NamApDung) THEN
        UPDATE NamApDung SET
            MaChuongTrinhNamApDung = p_MaChuongTrinhNamApDung,
            SoTinChiToiThieuTotNghiep = p_SoTinChiToiThieuTotNghiep,
            TongHocPhiToanKhoa = p_TongHocPhiToanKhoa,
            ChiTieuTuyenSinhHangNam = p_ChiTieuTuyenSinhHangNam,
            UpdatedAt = CURRENT_TIMESTAMP
        WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND NamApDung = p_NamApDung;
        SELECT nad.ID INTO v_ID FROM NamApDung nad WHERE nad.ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND nad.NamApDung = p_NamApDung;
        v_Result := 'UPDATED';
    ELSE
        INSERT INTO NamApDung (ChuongTrinhDaoTaoID, MaChuongTrinhNamApDung, SoTinChiToiThieuTotNghiep, TongHocPhiToanKhoa, NamApDung, ChiTieuTuyenSinhHangNam)
        VALUES (v_ChuongTrinhDaoTaoID, p_MaChuongTrinhNamApDung, p_SoTinChiToiThieuTotNghiep, p_TongHocPhiToanKhoa, p_NamApDung, p_ChiTieuTuyenSinhHangNam)
        RETURNING NamApDung.ID INTO v_ID;
        v_Result := 'INSERTED';
    END IF;
    
    RETURN QUERY SELECT v_Result, v_ID;
EXCEPTION 
    WHEN unique_violation THEN 
        RETURN QUERY SELECT ('ERROR|unique_violation|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN foreign_key_violation THEN 
        RETURN QUERY SELECT ('ERROR|foreign_key|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN OTHERS THEN 
        RETURN QUERY SELECT ('ERROR|system|' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Import_QuyetDinhCapPhep
-- Mô tả: Import / upsert quyết định cấp phép cho chương trình đào tạo
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Import_QuyetDinhCapPhep(
    p_TenChuongTrinhDaoTao VARCHAR(500),
    p_MaChuongTrinhDaoTao VARCHAR(50),
    p_MaLoaiQuyetDinh VARCHAR(2),
    p_MaHinhThucDaoTao VARCHAR(10),
    p_SoQuyetDinh VARCHAR(100) DEFAULT NULL,
    p_NgayBanHanhQuyetDinh VARCHAR(10) DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE 
    v_ID INT; 
    v_ChuongTrinhDaoTaoID INT;
    v_Ngay DATE; 
    v_Result VARCHAR(100);
BEGIN
    IF p_TenChuongTrinhDaoTao IS NULL OR TRIM(p_TenChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|TenChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaChuongTrinhDaoTao IS NULL OR TRIM(p_MaChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaLoaiQuyetDinh IS NULL OR TRIM(p_MaLoaiQuyetDinh) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaLoaiQuyetDinh|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaHinhThucDaoTao IS NULL OR TRIM(p_MaHinhThucDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaHinhThucDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_NgayBanHanhQuyetDinh IS NOT NULL AND TRIM(p_NgayBanHanhQuyetDinh) <> '' THEN
        BEGIN 
            v_Ngay := TO_DATE(p_NgayBanHanhQuyetDinh, 'DD/MM/YYYY'); 
        EXCEPTION WHEN OTHERS THEN 
            RETURN QUERY SELECT ('ERROR|NgayBanHanhQuyetDinh|Sai định dạng ngày: ' || p_NgayBanHanhQuyetDinh)::VARCHAR(1000), NULL::INT; 
            RETURN; 
        END;
    END IF;

    SELECT ID INTO v_ChuongTrinhDaoTaoID FROM ChuongTrinhDaoTao WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
    IF v_ChuongTrinhDaoTaoID IS NULL THEN 
        RETURN QUERY SELECT ('ERROR|MaChuongTrinhDaoTao|không tìm thấy: ' || p_MaChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    INSERT INTO QuyetDinhCapPhep (ChuongTrinhDaoTaoID, MaLoaiQuyetDinh, SoQuyetDinh, NgayBanHanhQuyetDinh, MaHinhThucDaoTao)
    VALUES (v_ChuongTrinhDaoTaoID, p_MaLoaiQuyetDinh, p_SoQuyetDinh, v_Ngay, p_MaHinhThucDaoTao)
    RETURNING ID INTO v_ID;
    v_Result := 'INSERTED';
    RETURN QUERY SELECT v_Result, v_ID;
EXCEPTION 
    WHEN unique_violation THEN RETURN QUERY SELECT ('ERROR|unique_violation|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN foreign_key_violation THEN RETURN QUERY SELECT ('ERROR|foreign_key|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Import_ThongTinKiemDinh
-- Mô tả: Import / upsert thông tin kiểm định cho chương trình đào tạo
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Import_ThongTinKiemDinh(
    p_TenChuongTrinhDaoTao VARCHAR(500),
    p_MaChuongTrinhDaoTao VARCHAR(50),
    p_MaToChucKiemDinh VARCHAR(50),
    p_MaKetQuaKiemDinh VARCHAR(2),
    p_SoQuyetDinh VARCHAR(100) DEFAULT NULL,
    p_NgayCapChungNhanKiemDinh VARCHAR(10) DEFAULT NULL,
    p_ThoiHanKiemDinh VARCHAR(10) DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE 
    v_ID INT; 
    v_ChuongTrinhDaoTaoID INT;
    v_NgayCap DATE; 
    v_ThoiHan DATE; 
    v_Result VARCHAR(100);
BEGIN
    IF p_TenChuongTrinhDaoTao IS NULL OR TRIM(p_TenChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|TenChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaChuongTrinhDaoTao IS NULL OR TRIM(p_MaChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaToChucKiemDinh IS NULL OR TRIM(p_MaToChucKiemDinh) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaToChucKiemDinh|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaKetQuaKiemDinh IS NULL OR TRIM(p_MaKetQuaKiemDinh) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaKetQuaKiemDinh|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_NgayCapChungNhanKiemDinh IS NOT NULL AND TRIM(p_NgayCapChungNhanKiemDinh) <> '' THEN
        BEGIN 
            v_NgayCap := TO_DATE(p_NgayCapChungNhanKiemDinh, 'DD/MM/YYYY'); 
        EXCEPTION WHEN OTHERS THEN 
            RETURN QUERY SELECT ('ERROR|NgayCapChungNhanKiemDinh|Sai định dạng ngày: ' || p_NgayCapChungNhanKiemDinh)::VARCHAR(1000), NULL::INT; 
            RETURN; 
        END;
    END IF;
    IF p_ThoiHanKiemDinh IS NOT NULL AND TRIM(p_ThoiHanKiemDinh) <> '' THEN
        BEGIN 
            v_ThoiHan := TO_DATE(p_ThoiHanKiemDinh, 'DD/MM/YYYY'); 
        EXCEPTION WHEN OTHERS THEN 
            RETURN QUERY SELECT ('ERROR|ThoiHanKiemDinh|Sai định dạng ngày: ' || p_ThoiHanKiemDinh)::VARCHAR(1000), NULL::INT; 
            RETURN; 
        END;
    END IF;

    SELECT ID INTO v_ChuongTrinhDaoTaoID FROM ChuongTrinhDaoTao WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
    IF v_ChuongTrinhDaoTaoID IS NULL THEN 
        RETURN QUERY SELECT ('ERROR|MaChuongTrinhDaoTao|không tìm thấy: ' || p_MaChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF EXISTS (SELECT 1 FROM ThongTinKiemDinh_CTDT WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND MaToChucKiemDinh = p_MaToChucKiemDinh) THEN
        UPDATE ThongTinKiemDinh_CTDT SET
            MaKetQuaKiemDinh = p_MaKetQuaKiemDinh,
            SoQuyetDinh = p_SoQuyetDinh,
            NgayCapChungNhanKiemDinh = v_NgayCap,
            ThoiHanKiemDinh = v_ThoiHan,
            UpdatedAt = CURRENT_TIMESTAMP
        WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND MaToChucKiemDinh = p_MaToChucKiemDinh;
        SELECT ID INTO v_ID FROM ThongTinKiemDinh_CTDT WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND MaToChucKiemDinh = p_MaToChucKiemDinh;
        v_Result := 'UPDATED';
    ELSE
        INSERT INTO ThongTinKiemDinh_CTDT (ChuongTrinhDaoTaoID, MaToChucKiemDinh, MaKetQuaKiemDinh, SoQuyetDinh, NgayCapChungNhanKiemDinh, ThoiHanKiemDinh)
        VALUES (v_ChuongTrinhDaoTaoID, p_MaToChucKiemDinh, p_MaKetQuaKiemDinh, p_SoQuyetDinh, v_NgayCap, v_ThoiHan)
        RETURNING ID INTO v_ID;
        v_Result := 'INSERTED';
    END IF;
    RETURN QUERY SELECT v_Result, v_ID;
EXCEPTION 
    WHEN unique_violation THEN RETURN QUERY SELECT ('ERROR|unique_violation|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN foreign_key_violation THEN RETURN QUERY SELECT ('ERROR|foreign_key|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Import_GiaHan
-- Mô tả: Import / upsert gia hạn cho chương trình đào tạo
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Import_GiaHan(
    p_TenChuongTrinhDaoTao VARCHAR(500),
    p_MaChuongTrinhDaoTao VARCHAR(50),
    p_SoQuyetDinhGiaHan VARCHAR(100),
    p_NgayBanHanhVanBanGiaHan VARCHAR(10),
    p_GiaHanLanThu INT DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE 
    v_ID INT; 
    v_ChuongTrinhDaoTaoID INT;
    v_Ngay DATE; 
    v_Result VARCHAR(100);
BEGIN
    IF p_TenChuongTrinhDaoTao IS NULL OR TRIM(p_TenChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|TenChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaChuongTrinhDaoTao IS NULL OR TRIM(p_MaChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_SoQuyetDinhGiaHan IS NULL OR TRIM(p_SoQuyetDinhGiaHan) = '' THEN 
        RETURN QUERY SELECT 'ERROR|SoQuyetDinhGiaHan|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_NgayBanHanhVanBanGiaHan IS NULL OR TRIM(p_NgayBanHanhVanBanGiaHan) = '' THEN 
        RETURN QUERY SELECT 'ERROR|NgayBanHanhVanBanGiaHan|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    BEGIN 
        v_Ngay := TO_DATE(p_NgayBanHanhVanBanGiaHan, 'DD/MM/YYYY'); 
    EXCEPTION WHEN OTHERS THEN 
        RETURN QUERY SELECT ('ERROR|NgayBanHanhVanBanGiaHan|Sai định dạng ngày: ' || p_NgayBanHanhVanBanGiaHan)::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END;

    SELECT ID INTO v_ChuongTrinhDaoTaoID FROM ChuongTrinhDaoTao WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
    
    IF v_ChuongTrinhDaoTaoID IS NULL THEN 
        RETURN QUERY SELECT ('ERROR|MaChuongTrinhDaoTao|không tìm thấy: ' || p_MaChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    INSERT INTO GiaHan (ChuongTrinhDaoTaoID, SoQuyetDinhGiaHan, NgayBanHanhVanBanGiaHan, GiaHanLanThu)
    VALUES (v_ChuongTrinhDaoTaoID, p_SoQuyetDinhGiaHan, v_Ngay, p_GiaHanLanThu)
    RETURNING ID INTO v_ID;
    v_Result := 'INSERTED';
    RETURN QUERY SELECT v_Result, v_ID;
EXCEPTION 
    WHEN unique_violation THEN RETURN QUERY SELECT ('ERROR|unique_violation|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN foreign_key_violation THEN RETURN QUERY SELECT ('ERROR|foreign_key|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Import_NgonNguGiangDay
-- Mô tả: Import / upsert ngon ngữ giảng dạy cho chương trình đào tạo
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Import_NgonNguGiangDay(
    p_TenChuongTrinhDaoTao VARCHAR(500),
    p_MaChuongTrinhDaoTao VARCHAR(50),
    p_MaNgonNguGiangDay VARCHAR(10),
    p_MaTrinhDoNgonNguDauVao INT DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE 
    v_ID INT; 
    v_ChuongTrinhDaoTaoID INT;
    v_Result VARCHAR(100);
BEGIN
    IF p_TenChuongTrinhDaoTao IS NULL OR TRIM(p_TenChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|TenChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaChuongTrinhDaoTao IS NULL OR TRIM(p_MaChuongTrinhDaoTao) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaChuongTrinhDaoTao|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF p_MaNgonNguGiangDay IS NULL OR TRIM(p_MaNgonNguGiangDay) = '' THEN 
        RETURN QUERY SELECT 'ERROR|MaNgonNguGiangDay|bắt buộc nhập'::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    SELECT ID INTO v_ChuongTrinhDaoTaoID FROM ChuongTrinhDaoTao WHERE MaChuongTrinhDaoTao = p_MaChuongTrinhDaoTao;
    IF v_ChuongTrinhDaoTaoID IS NULL THEN 
        RETURN QUERY SELECT ('ERROR|MaChuongTrinhDaoTao|không tìm thấy: ' || p_MaChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; 
        RETURN; 
    END IF;

    IF NOT EXISTS (SELECT 1 FROM DM_NgoaiNgu WHERE Ma = p_MaNgonNguGiangDay) THEN
        RETURN QUERY SELECT ('ERROR|MaNgonNguGiangDay|không tìm thấy trong DM: ' || p_MaNgonNguGiangDay)::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;
    IF p_MaTrinhDoNgonNguDauVao IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DM_KhungNangLucNgoaiNgu WHERE Ma = p_MaTrinhDoNgonNguDauVao) THEN
        RETURN QUERY SELECT ('ERROR|MaTrinhDoNgonNguDauVao|không tìm thấy trong DM: ' || p_MaTrinhDoNgonNguDauVao)::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    IF EXISTS (SELECT 1 FROM NgonNguGiangDay WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND MaNgonNguGiangDay = p_MaNgonNguGiangDay) THEN
        UPDATE NgonNguGiangDay SET
            MaTrinhDoNgonNguDauVao = p_MaTrinhDoNgonNguDauVao,
            UpdatedAt = CURRENT_TIMESTAMP
        WHERE ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND MaNgonNguGiangDay = p_MaNgonNguGiangDay;
            SELECT NgonNguGiangDay.ID INTO v_ID FROM NgonNguGiangDay WHERE NgonNguGiangDay.ChuongTrinhDaoTaoID = v_ChuongTrinhDaoTaoID AND NgonNguGiangDay.MaNgonNguGiangDay = p_MaNgonNguGiangDay;
        v_Result := 'UPDATED';
    ELSE
        INSERT INTO NgonNguGiangDay (ChuongTrinhDaoTaoID, MaNgonNguGiangDay, MaTrinhDoNgonNguDauVao)
        VALUES (v_ChuongTrinhDaoTaoID, p_MaNgonNguGiangDay, p_MaTrinhDoNgonNguDauVao)
            RETURNING NgonNguGiangDay.ID INTO v_ID;
        v_Result := 'INSERTED';
    END IF;
    RETURN QUERY SELECT v_Result, v_ID;
EXCEPTION 
    WHEN unique_violation THEN RETURN QUERY SELECT ('ERROR|unique_violation|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN foreign_key_violation THEN RETURN QUERY SELECT ('ERROR|foreign_key|' || SQLERRM)::VARCHAR(1000), NULL::INT;
    WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Update_ChuongTrinhDaoTao
-- Mô tả: Cập nhật Chương trình đào tạo theo ID
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Update_ChuongTrinhDaoTao(
    p_ID INT,
    p_MaNganhDaoTao VARCHAR(20) DEFAULT NULL,
    p_MaChuongTrinhDaoTao VARCHAR(50) DEFAULT NULL,
    p_TenChuongTrinh VARCHAR(500) DEFAULT NULL,
    p_TenChuongTrinhTiengAnh VARCHAR(500) DEFAULT NULL,
    p_NamBatDauTuyenSinh INT DEFAULT NULL,
    p_TenCoSoDaoTaoNuocNgoai VARCHAR(500) DEFAULT NULL,
    p_MaLoaiChuongTrinhDaoTao INT DEFAULT NULL,
    p_MaHinhThucDaoTao VARCHAR(10) DEFAULT NULL,
    p_MaLoaiChuongTrinhLienKetDaoTao INT DEFAULT NULL,
    p_DiaDiemDaoTao VARCHAR(500) DEFAULT NULL,
    p_MaHocCheDaoTao INT DEFAULT NULL,
    p_MaQuocGiaTruSoChinh VARCHAR(10) DEFAULT NULL,
    p_NgayBanHanhChuanDauRa VARCHAR(10) DEFAULT NULL,
    p_MaTrinhDoDaoTao INT DEFAULT NULL,
    p_ThoiGianDaoTaoChuan INT DEFAULT NULL,
    p_ChuanDauRa TEXT DEFAULT NULL,
    p_MaDonViCapBang INT DEFAULT NULL,
    p_CacLoaiChungChiChapThuan VARCHAR(500) DEFAULT NULL,
    p_DonViThucHienChuongTrinh VARCHAR(500) DEFAULT NULL,
    p_MaTrangThaiChuongTrinh INT DEFAULT NULL,
    p_ChuanDauRaNgoaiNgu TEXT DEFAULT NULL,
    p_ChuanDauRaTinHoc TEXT DEFAULT NULL,
    p_HocPhiTaiVietNam NUMERIC DEFAULT NULL,
    p_HocPhiTaiNuocNgoai NUMERIC DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE
    v_NgayBanHanh DATE := NULL;
    v_ID INT;
BEGIN
    IF p_ID IS NULL THEN
        RETURN QUERY SELECT 'ERROR|ID|bắt buộc nhập'::VARCHAR(1000), NULL::INT; RETURN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ChuongTrinhDaoTao WHERE ChuongTrinhDaoTao.ID = p_ID) THEN
        RETURN QUERY SELECT ('ERROR|ID|không tìm thấy ID '||p_ID)::VARCHAR(1000), NULL::INT; RETURN;
    END IF;

    IF p_NgayBanHanhChuanDauRa IS NOT NULL AND TRIM(p_NgayBanHanhChuanDauRa) <> '' THEN
        BEGIN v_NgayBanHanh := TO_DATE(p_NgayBanHanhChuanDauRa, 'DD/MM/YYYY');
        EXCEPTION WHEN OTHERS THEN
            RETURN QUERY SELECT ('ERROR|NgayBanHanhChuanDauRa|Sai định dạng ngày')::VARCHAR(1000), NULL::INT; RETURN;
        END;
    END IF;

    IF p_MaLoaiChuongTrinhDaoTao IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM DM_LoaiChuongTrinhDaoTao WHERE Ma = p_MaLoaiChuongTrinhDaoTao) THEN
             RETURN QUERY SELECT ('ERROR|MaLoaiChuongTrinhDaoTao|không tìm thấy trong DM: ' || p_MaLoaiChuongTrinhDaoTao)::VARCHAR(1000), NULL::INT; RETURN;
        END IF;
    END IF;

    UPDATE ChuongTrinhDaoTao SET
        MaNganhDaoTao = COALESCE(p_MaNganhDaoTao, MaNganhDaoTao),
        MaChuongTrinhDaoTao = COALESCE(p_MaChuongTrinhDaoTao, MaChuongTrinhDaoTao),
        TenChuongTrinh = COALESCE(p_TenChuongTrinh, TenChuongTrinh),
        TenChuongTrinhTiengAnh = COALESCE(p_TenChuongTrinhTiengAnh, TenChuongTrinhTiengAnh),
        NamBatDauTuyenSinh = COALESCE(p_NamBatDauTuyenSinh, NamBatDauTuyenSinh),
        TenCoSoDaoTaoNuocNgoai = COALESCE(p_TenCoSoDaoTaoNuocNgoai, TenCoSoDaoTaoNuocNgoai),
        MaLoaiChuongTrinhDaoTao = COALESCE(p_MaLoaiChuongTrinhDaoTao, MaLoaiChuongTrinhDaoTao),
        MaHinhThucDaoTao = COALESCE(p_MaHinhThucDaoTao, MaHinhThucDaoTao),
        MaLoaiChuongTrinhLienKetDaoTao = COALESCE(p_MaLoaiChuongTrinhLienKetDaoTao, MaLoaiChuongTrinhLienKetDaoTao),
        DiaDiemDaoTao = COALESCE(p_DiaDiemDaoTao, DiaDiemDaoTao),
        MaHocCheDaoTao = COALESCE(p_MaHocCheDaoTao, MaHocCheDaoTao),
        MaQuocGiaTruSoChinh = COALESCE(p_MaQuocGiaTruSoChinh, MaQuocGiaTruSoChinh),
        NgayBanHanhChuanDauRa = COALESCE(v_NgayBanHanh, NgayBanHanhChuanDauRa),
        MaTrinhDoDaoTao = COALESCE(p_MaTrinhDoDaoTao, MaTrinhDoDaoTao),
        ThoiGianDaoTaoChuan = COALESCE(p_ThoiGianDaoTaoChuan, ThoiGianDaoTaoChuan),
        ChuanDauRa = COALESCE(p_ChuanDauRa, ChuanDauRa),
        MaDonViCapBang = COALESCE(p_MaDonViCapBang, MaDonViCapBang),
        CacLoaiChungChiChapThuan = COALESCE(p_CacLoaiChungChiChapThuan, CacLoaiChungChiChapThuan),
        DonViThucHienChuongTrinh = COALESCE(p_DonViThucHienChuongTrinh, DonViThucHienChuongTrinh),
        MaTrangThaiChuongTrinh = COALESCE(p_MaTrangThaiChuongTrinh, MaTrangThaiChuongTrinh),
        ChuanDauRaNgoaiNgu = COALESCE(p_ChuanDauRaNgoaiNgu, ChuanDauRaNgoaiNgu),
        ChuanDauRaTinHoc = COALESCE(p_ChuanDauRaTinHoc, ChuanDauRaTinHoc),
        HocPhiTaiVietNam = COALESCE(p_HocPhiTaiVietNam, HocPhiTaiVietNam),
        HocPhiTaiNuocNgoai = COALESCE(p_HocPhiTaiNuocNgoai, HocPhiTaiNuocNgoai),
        UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;

    SELECT ID INTO v_ID FROM ChuongTrinhDaoTao WHERE ChuongTrinhDaoTao.ID = p_ID;
    RETURN QUERY SELECT 'UPDATED'::VARCHAR(1000), v_ID;
EXCEPTION WHEN OTHERS THEN
    RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Update_NamApDung
-- Mô tả: Cập nhật năm áp dụng theo ID
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Update_NamApDung(
    p_ID INT,
    p_ChuongTrinhDaoTaoID INT DEFAULT NULL,
    p_MaChuongTrinhNamApDung VARCHAR(50) DEFAULT NULL,
    p_SoTinChiToiThieuTotNghiep INT DEFAULT NULL,
    p_TongHocPhiToanKhoa NUMERIC DEFAULT NULL,
    p_NamApDung INT DEFAULT NULL,
    p_ChiTieuTuyenSinhHangNam INT DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE v_ID INT;
BEGIN
    IF p_ID IS NULL THEN RETURN QUERY SELECT 'ERROR|ID|bắt buộc nhập'::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF NOT EXISTS (SELECT 1 FROM NamApDung WHERE NamApDung.ID = p_ID) THEN RETURN QUERY SELECT ('ERROR|ID|không tìm thấy ID '||p_ID)::VARCHAR(1000), NULL::INT; RETURN; END IF;
    UPDATE NamApDung SET
        ChuongTrinhDaoTaoID = COALESCE(p_ChuongTrinhDaoTaoID, ChuongTrinhDaoTaoID),
        MaChuongTrinhNamApDung = COALESCE(p_MaChuongTrinhNamApDung, MaChuongTrinhNamApDung),
        SoTinChiToiThieuTotNghiep = COALESCE(p_SoTinChiToiThieuTotNghiep, SoTinChiToiThieuTotNghiep),
        TongHocPhiToanKhoa = COALESCE(p_TongHocPhiToanKhoa, TongHocPhiToanKhoa),
        NamApDung = COALESCE(p_NamApDung, NamApDung),
        ChiTieuTuyenSinhHangNam = COALESCE(p_ChiTieuTuyenSinhHangNam, ChiTieuTuyenSinhHangNam),
        UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;
    SELECT ID INTO v_ID FROM NamApDung WHERE NamApDung.ID = p_ID;
    RETURN QUERY SELECT 'UPDATED'::VARCHAR(1000), v_ID;
EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Update_QuyetDinhCapPhep
-- Mô tả: Cập nhật Quyết định cấp phép theo ID
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Update_QuyetDinhCapPhep(
    p_ID INT,
    p_ChuongTrinhDaoTaoID INT DEFAULT NULL,
    p_MaLoaiQuyetDinh VARCHAR(2) DEFAULT NULL,
    p_SoQuyetDinh VARCHAR(100) DEFAULT NULL,
    p_NgayBanHanhQuyetDinh VARCHAR(10) DEFAULT NULL,
    p_MaHinhThucDaoTao VARCHAR(10) DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE v_Ngay DATE; v_ID INT;
BEGIN
    IF p_ID IS NULL THEN RETURN QUERY SELECT 'ERROR|ID|bắt buộc nhập'::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF NOT EXISTS (SELECT 1 FROM QuyetDinhCapPhep WHERE QuyetDinhCapPhep.ID = p_ID) THEN RETURN QUERY SELECT ('ERROR|ID|không tìm thấy ID '||p_ID)::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF p_NgayBanHanhQuyetDinh IS NOT NULL AND TRIM(p_NgayBanHanhQuyetDinh) <> '' THEN
        BEGIN v_Ngay := TO_DATE(p_NgayBanHanhQuyetDinh, 'DD/MM/YYYY'); EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|NgayBanHanhQuyetDinh|Sai định dạng ngày')::VARCHAR(1000), NULL::INT; RETURN; END;
    END IF;
    UPDATE QuyetDinhCapPhep SET
        ChuongTrinhDaoTaoID = COALESCE(p_ChuongTrinhDaoTaoID, ChuongTrinhDaoTaoID),
        MaLoaiQuyetDinh = COALESCE(p_MaLoaiQuyetDinh, MaLoaiQuyetDinh),
        SoQuyetDinh = COALESCE(p_SoQuyetDinh, SoQuyetDinh),
        NgayBanHanhQuyetDinh = COALESCE(v_Ngay, NgayBanHanhQuyetDinh),
        MaHinhThucDaoTao = COALESCE(p_MaHinhThucDaoTao, MaHinhThucDaoTao),
        UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;
    SELECT ID INTO v_ID FROM QuyetDinhCapPhep WHERE QuyetDinhCapPhep.ID = p_ID;
    RETURN QUERY SELECT 'UPDATED'::VARCHAR(1000), v_ID;
EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Update_ThongTinKiemDinh
-- Mô tả: Cập nhật Thông tin kiểm định theo ID
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Update_ThongTinKiemDinh(
    p_ID INT,
    p_ChuongTrinhDaoTaoID INT DEFAULT NULL,
    p_MaToChucKiemDinh VARCHAR(50) DEFAULT NULL,
    p_MaKetQuaKiemDinh VARCHAR(2) DEFAULT NULL,
    p_SoQuyetDinh VARCHAR(100) DEFAULT NULL,
    p_NgayCapChungNhanKiemDinh VARCHAR(10) DEFAULT NULL,
    p_ThoiHanKiemDinh VARCHAR(10) DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE v_NgayCap DATE; v_ThoiHan DATE; v_ID INT;
BEGIN
    IF p_ID IS NULL THEN RETURN QUERY SELECT 'ERROR|ID|bắt buộc nhập'::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF NOT EXISTS (SELECT 1 FROM ThongTinKiemDinh_CTDT WHERE ThongTinKiemDinh_CTDT.ID = p_ID) THEN RETURN QUERY SELECT ('ERROR|ID|không tìm thấy ID '||p_ID)::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF p_NgayCapChungNhanKiemDinh IS NOT NULL AND TRIM(p_NgayCapChungNhanKiemDinh) <> '' THEN
        BEGIN v_NgayCap := TO_DATE(p_NgayCapChungNhanKiemDinh, 'DD/MM/YYYY'); EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|NgayCapChungNhanKiemDinh|Sai định dạng ngày')::VARCHAR(1000), NULL::INT; RETURN; END;
    END IF;
    IF p_ThoiHanKiemDinh IS NOT NULL AND TRIM(p_ThoiHanKiemDinh) <> '' THEN
        BEGIN v_ThoiHan := TO_DATE(p_ThoiHanKiemDinh, 'DD/MM/YYYY'); EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|ThoiHanKiemDinh|Sai định dạng ngày')::VARCHAR(1000), NULL::INT; RETURN; END;
    END IF;
    UPDATE ThongTinKiemDinh_CTDT SET
        ChuongTrinhDaoTaoID = COALESCE(p_ChuongTrinhDaoTaoID, ChuongTrinhDaoTaoID),
        MaToChucKiemDinh = COALESCE(p_MaToChucKiemDinh, MaToChucKiemDinh),
        MaKetQuaKiemDinh = COALESCE(p_MaKetQuaKiemDinh, MaKetQuaKiemDinh),
        SoQuyetDinh = COALESCE(p_SoQuyetDinh, SoQuyetDinh),
        NgayCapChungNhanKiemDinh = COALESCE(v_NgayCap, NgayCapChungNhanKiemDinh),
        ThoiHanKiemDinh = COALESCE(v_ThoiHan, ThoiHanKiemDinh),
        UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;
    SELECT ID INTO v_ID FROM ThongTinKiemDinh_CTDT WHERE ThongTinKiemDinh_CTDT.ID = p_ID;
    RETURN QUERY SELECT 'UPDATED'::VARCHAR(1000), v_ID;
EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Update_GiaHan
-- Mô tả: Cập nhật gia hạn theo ID
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Update_GiaHan(
    p_ID INT,
    p_ChuongTrinhDaoTaoID INT DEFAULT NULL,
    p_SoQuyetDinhGiaHan VARCHAR(100) DEFAULT NULL,
    p_NgayBanHanhVanBanGiaHan VARCHAR(10) DEFAULT NULL,
    p_GiaHanLanThu INT DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE v_Ngay DATE; v_ID INT;
BEGIN
    IF p_ID IS NULL THEN RETURN QUERY SELECT 'ERROR|ID|bắt buộc nhập'::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF NOT EXISTS (SELECT 1 FROM GiaHan WHERE GiaHan.ID = p_ID) THEN RETURN QUERY SELECT ('ERROR|ID|không tìm thấy ID '||p_ID)::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF p_NgayBanHanhVanBanGiaHan IS NOT NULL AND TRIM(p_NgayBanHanhVanBanGiaHan) <> '' THEN
        BEGIN v_Ngay := TO_DATE(p_NgayBanHanhVanBanGiaHan, 'DD/MM/YYYY'); EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|NgayBanHanhVanBanGiaHan|Sai định dạng ngày')::VARCHAR(1000), NULL::INT; RETURN; END;
    END IF;
    UPDATE GiaHan SET
        ChuongTrinhDaoTaoID = COALESCE(p_ChuongTrinhDaoTaoID, ChuongTrinhDaoTaoID),
        SoQuyetDinhGiaHan = COALESCE(p_SoQuyetDinhGiaHan, SoQuyetDinhGiaHan),
        NgayBanHanhVanBanGiaHan = COALESCE(v_Ngay, NgayBanHanhVanBanGiaHan),
        GiaHanLanThu = COALESCE(p_GiaHanLanThu, GiaHanLanThu),
        UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;
    SELECT ID INTO v_ID FROM GiaHan WHERE GiaHan.ID = p_ID;
    RETURN QUERY SELECT 'UPDATED'::VARCHAR(1000), v_ID;
EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Update_NgonNguGiangDay
-- Mô tả: Cập nhật ngôn ngữ giảng dạy theo ID
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Update_NgonNguGiangDay(
    p_ID INT,
    p_ChuongTrinhDaoTaoID INT DEFAULT NULL,
    p_MaNgonNguGiangDay VARCHAR(10) DEFAULT NULL,
    p_MaTrinhDoNgonNguDauVao INT DEFAULT NULL
) RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
DECLARE v_ID INT;
BEGIN
    IF p_ID IS NULL THEN RETURN QUERY SELECT 'ERROR|ID|bắt buộc nhập'::VARCHAR(1000), NULL::INT; RETURN; END IF;
    IF NOT EXISTS (SELECT 1 FROM NgonNguGiangDay WHERE NgonNguGiangDay.ID = p_ID) THEN RETURN QUERY SELECT ('ERROR|ID|không tìm thấy ID '||p_ID)::VARCHAR(1000), NULL::INT; RETURN; END IF;
    UPDATE NgonNguGiangDay SET
        ChuongTrinhDaoTaoID = COALESCE(p_ChuongTrinhDaoTaoID, ChuongTrinhDaoTaoID),
        MaNgonNguGiangDay = COALESCE(p_MaNgonNguGiangDay, MaNgonNguGiangDay),
        MaTrinhDoNgonNguDauVao = COALESCE(p_MaTrinhDoNgonNguDauVao, MaTrinhDoNgonNguDauVao),
        UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;
    SELECT ID INTO v_ID FROM NgonNguGiangDay WHERE NgonNguGiangDay.ID = p_ID;
    RETURN QUERY SELECT 'UPDATED'::VARCHAR(1000), v_ID;
EXCEPTION WHEN OTHERS THEN RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Delete_ChuongTrinhDaoTao
-- Mô tả: Xóa mềm thông tin chương trình đào tạo theo ID (Cascading Soft-Delete)
-- PostgreSQL Version
-- =============================================
CREATE OR REPLACE FUNCTION FN_Delete_ChuongTrinhDaoTao(p_ID INT)
RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
BEGIN
    IF p_ID IS NULL THEN
        RETURN QUERY SELECT 'ERROR|ID|ID is required'::VARCHAR(1000), NULL::INT; RETURN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ChuongTrinhDaoTao WHERE ChuongTrinhDaoTao.ID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE) THEN
        RETURN QUERY SELECT ('ERROR|ID|Not found '||p_ID)::VARCHAR(1000), NULL::INT; RETURN;
    END IF;

    UPDATE GiaHan SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP WHERE GiaHan.ChuongTrinhDaoTaoID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE;
    UPDATE QuyetDinhCapPhep SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP WHERE QuyetDinhCapPhep.ChuongTrinhDaoTaoID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE;
    UPDATE ThongTinKiemDinh_CTDT SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP WHERE ThongTinKiemDinh_CTDT.ChuongTrinhDaoTaoID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE;
    UPDATE NamApDung SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP WHERE NamApDung.ChuongTrinhDaoTaoID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE;
    UPDATE NgonNguGiangDay SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP WHERE NgonNguGiangDay.ChuongTrinhDaoTaoID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE;

    UPDATE ChuongTrinhDaoTao 
    SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP 
    WHERE ChuongTrinhDaoTao.ID = p_ID;

    RETURN QUERY SELECT 'DELETED'::VARCHAR(1000), p_ID;
EXCEPTION WHEN OTHERS THEN
    RETURN QUERY SELECT ('ERROR|system|'||SQLERRM)::VARCHAR(1000), NULL::INT; 
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Delete_NamApDung
-- Mô tả: Xóa mềm bản ghi NamApDung theo ID
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE FUNCTION FN_Delete_NamApDung(
    p_ID INT
)
RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NamApDung WHERE ID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE) THEN
        RETURN QUERY SELECT 'NOT_FOUND'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    UPDATE NamApDung
    SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;

    RETURN QUERY SELECT 'DELETED'::VARCHAR(1000), p_ID;
EXCEPTION
    WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|system|Lỗi hệ thống: ' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Delete_QuyetDinhCapPhep
-- Mô tả: Xóa mềm bản ghi QuyetDinhCapPhep theo ID
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE FUNCTION FN_Delete_QuyetDinhCapPhep(
    p_ID INT
)
RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
BEGIN
    IF NOT EXISTS (SELECT 1 FROM QuyetDinhCapPhep WHERE ID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE) THEN
        RETURN QUERY SELECT 'NOT_FOUND'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    UPDATE QuyetDinhCapPhep
    SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;

    RETURN QUERY SELECT 'DELETED'::VARCHAR(1000), p_ID;
EXCEPTION
    WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|system|Lỗi hệ thống: ' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Delete_ThongTinKiemDinh
-- Mô tả: Xóa mềm bản ghi ThongTinKiemDinh_CTDT theo ID
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE FUNCTION FN_Delete_ThongTinKiemDinh(
    p_ID INT
)
RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
BEGIN
    IF NOT EXISTS (SELECT 1 FROM ThongTinKiemDinh_CTDT WHERE ID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE) THEN
        RETURN QUERY SELECT 'NOT_FOUND'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    UPDATE ThongTinKiemDinh_CTDT
    SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;

    RETURN QUERY SELECT 'DELETED'::VARCHAR(1000), p_ID;
EXCEPTION
    WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|system|Lỗi hệ thống: ' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Delete_GiaHan
-- Mô tả: Xóa mềm bản ghi GiaHan theo ID
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE FUNCTION FN_Delete_GiaHan(
    p_ID INT
)
RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
BEGIN
    IF NOT EXISTS (SELECT 1 FROM GiaHan WHERE ID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE) THEN
        RETURN QUERY SELECT 'NOT_FOUND'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    UPDATE GiaHan
    SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;

    RETURN QUERY SELECT 'DELETED'::VARCHAR(1000), p_ID;
EXCEPTION
    WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|system|Lỗi hệ thống: ' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- Function: FN_Delete_NgonNguGiangDay
-- Mô tả: Xóa mềm bản ghi NgonNguGiangDay theo ID
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE FUNCTION FN_Delete_NgonNguGiangDay(
    p_ID INT
)
RETURNS TABLE(Result VARCHAR(1000), ID INT) AS $$
#variable_conflict use_column
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NgonNguGiangDay WHERE ID = p_ID AND COALESCE(IsDeleted, FALSE) = FALSE) THEN
        RETURN QUERY SELECT 'NOT_FOUND'::VARCHAR(1000), NULL::INT;
        RETURN;
    END IF;

    UPDATE NgonNguGiangDay
    SET IsDeleted = TRUE, DeletedAt = CURRENT_TIMESTAMP, UpdatedAt = CURRENT_TIMESTAMP
    WHERE ID = p_ID;

    RETURN QUERY SELECT 'DELETED'::VARCHAR(1000), p_ID;
EXCEPTION
    WHEN OTHERS THEN
        RETURN QUERY SELECT ('ERROR|system|Lỗi hệ thống: ' || SQLERRM)::VARCHAR(1000), NULL::INT;
END;
$$ LANGUAGE plpgsql;



-- ============================================================================

-- Reporting views (hide soft-deleted records)

-- ============================================================================



-- =============================================
-- View: V_ChuongTrinhDaoTao
-- Mô tả: Hiển thị thông tin chương trình đào tạo (Section I)
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE VIEW V_ChuongTrinhDaoTao AS
SELECT 
    ctdt.ID,
    ctdt.MaNganhDaoTao,
    ctdt.MaChuongTrinhDaoTao,
    ctdt.TenChuongTrinh,
    ctdt.TenChuongTrinhTiengAnh,
    ctdt.NamBatDauTuyenSinh,
    ctdt.TenCoSoDaoTaoNuocNgoai,
    lctdt.TenLoaiHinh AS LoaiChuongTrinhDaoTao,
    htdt.TenHinhThuc AS HinhThucDaoTao,
    lclkdt.TenLoai AS LoaiChuongTrinhLienKetDaoTao,
    ctdt.DiaDiemDaoTao,
    hcdt.TenHocChe AS HocCheDaoTao,
    qt.TenNuoc AS QuocGiaTruSoChinh,
    TO_CHAR(ctdt.NgayBanHanhChuanDauRa, 'DD/MM/YYYY') AS NgayBanHanhChuanDauRa,
    tddt.TenTrinhDo AS TrinhDoDaoTao,
    ctdt.ThoiGianDaoTaoChuan,
    ctdt.ChuanDauRa,
    dvcb.TenDonVi AS DonViCapBang,
    ctdt.CacLoaiChungChiChapThuan,
    ctdt.DonViThucHienChuongTrinh,
    ttct.TenTrangThai AS TrangThaiChuongTrinh,
    ctdt.ChuanDauRaNgoaiNgu,
    ctdt.ChuanDauRaTinHoc,
    ctdt.HocPhiTaiVietNam,
    ctdt.HocPhiTaiNuocNgoai
FROM ChuongTrinhDaoTao ctdt
LEFT JOIN DM_LoaiChuongTrinhDaoTao lctdt ON ctdt.MaLoaiChuongTrinhDaoTao = lctdt.Ma
LEFT JOIN DM_HinhThucDaoTao htdt ON ctdt.MaHinhThucDaoTao = htdt.Ma
LEFT JOIN DM_LoaiChuongTrinhLienKetDaoTao lclkdt ON ctdt.MaLoaiChuongTrinhLienKetDaoTao = lclkdt.Ma
LEFT JOIN DM_HocCheDaoTao hcdt ON ctdt.MaHocCheDaoTao = hcdt.Ma
LEFT JOIN DM_QuocTich qt ON ctdt.MaQuocGiaTruSoChinh = qt.Ma
LEFT JOIN DM_TrinhDoDaoTao tddt ON ctdt.MaTrinhDoDaoTao = tddt.Ma
LEFT JOIN DM_DonViCapBang dvcb ON ctdt.MaDonViCapBang = dvcb.Ma
LEFT JOIN DM_TrangThaiChuongTrinhDaoTao ttct ON ctdt.MaTrangThaiChuongTrinh = ttct.Ma
WHERE COALESCE(ctdt.IsDeleted, FALSE) = FALSE;

-- =============================================
-- View: V_NamApDung
-- Mô tả: Hiển thị danh sách năm áp dụng chương trình (Section II)
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE VIEW V_NamApDung AS
SELECT 
    nad.ID,
    ctdt.TenChuongTrinh AS TenChuongTrinhDaoTao,
    ctdt.MaChuongTrinhDaoTao,
    nad.MaChuongTrinhNamApDung,
    nad.SoTinChiToiThieuTotNghiep,
    nad.TongHocPhiToanKhoa,
    nad.NamApDung,
    nad.ChiTieuTuyenSinhHangNam
FROM NamApDung nad
INNER JOIN ChuongTrinhDaoTao ctdt ON nad.ChuongTrinhDaoTaoID = ctdt.ID
WHERE COALESCE(nad.IsDeleted, FALSE) = FALSE AND COALESCE(ctdt.IsDeleted, FALSE) = FALSE;

-- =============================================
-- View: V_QuyetDinhCapPhep
-- Mô tả: Hiển thị quyết định cấp phép chương trình (Section III)
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE VIEW V_QuyetDinhCapPhep AS
SELECT 
    qdcp.ID,
    ctdt.TenChuongTrinh AS TenChuongTrinhDaoTao,
    ctdt.MaChuongTrinhDaoTao,
    lqd.TenQuyetDinh AS LoaiQuyetDinh,
    qdcp.SoQuyetDinh,
    TO_CHAR(qdcp.NgayBanHanhQuyetDinh, 'DD/MM/YYYY') AS NgayBanHanhQuyetDinh,
    htdt.TenHinhThuc AS HinhThucDaoTao
FROM QuyetDinhCapPhep qdcp
INNER JOIN ChuongTrinhDaoTao ctdt ON qdcp.ChuongTrinhDaoTaoID = ctdt.ID
INNER JOIN DM_LoaiQuyetDinhCTDT lqd ON qdcp.MaLoaiQuyetDinh = lqd.Ma
INNER JOIN DM_HinhThucDaoTao htdt ON qdcp.MaHinhThucDaoTao = htdt.Ma
WHERE COALESCE(qdcp.IsDeleted, FALSE) = FALSE AND COALESCE(ctdt.IsDeleted, FALSE) = FALSE;

-- =============================================
-- View: V_ThongTinKiemDinh
-- Mô tả: Hiển thị thông tin kiểm định chương trình (Section IV)
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE VIEW V_ThongTinKiemDinh_CTDT AS
SELECT 
    ttkd.ID,
    ctdt.TenChuongTrinh AS TenChuongTrinhDaoTao,
    ctdt.MaChuongTrinhDaoTao,
    tckd.TenToChuc AS ToChucKiemDinh,
    kqkd.TenKetQua AS KetQuaKiemDinh,
    ttkd.SoQuyetDinh,
    TO_CHAR(ttkd.NgayCapChungNhanKiemDinh, 'DD/MM/YYYY') AS NgayCapChungNhanKiemDinh,
    TO_CHAR(ttkd.ThoiHanKiemDinh, 'DD/MM/YYYY') AS ThoiHanKiemDinh
FROM ThongTinKiemDinh_CTDT ttkd
INNER JOIN ChuongTrinhDaoTao ctdt ON ttkd.ChuongTrinhDaoTaoID = ctdt.ID
INNER JOIN DM_ToChucKiemDinh tckd ON ttkd.MaToChucKiemDinh = tckd.Ma
INNER JOIN DM_KetQuaKiemDinh kqkd ON ttkd.MaKetQuaKiemDinh = kqkd.Ma
WHERE COALESCE(ttkd.IsDeleted, FALSE) = FALSE AND COALESCE(ctdt.IsDeleted, FALSE) = FALSE;

-- =============================================
-- View: V_GiaHan
-- Mô tả: Hiển thị danh sách gia hạn chương trình (Section V)
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE VIEW V_GiaHan AS
SELECT 
    gh.ID,
    ctdt.TenChuongTrinh AS TenChuongTrinhDaoTao,
    ctdt.MaChuongTrinhDaoTao,
    gh.SoQuyetDinhGiaHan,
    TO_CHAR(gh.NgayBanHanhVanBanGiaHan, 'DD/MM/YYYY') AS NgayBanHanhVanBanGiaHan,
    gh.GiaHanLanThu
FROM GiaHan gh
INNER JOIN ChuongTrinhDaoTao ctdt ON gh.ChuongTrinhDaoTaoID = ctdt.ID
WHERE COALESCE(gh.IsDeleted, FALSE) = FALSE AND COALESCE(ctdt.IsDeleted, FALSE) = FALSE;

-- =============================================
-- View: V_NgonNguGiangDay
-- Mô tả: Hiển thị danh sách ngôn ngữ giảng dạy (Section VI)
-- PostgreSQL Version
-- =============================================

CREATE OR REPLACE VIEW V_NgonNguGiangDay AS
SELECT 
    nngd.ID,
    ctdt.TenChuongTrinh AS TenChuongTrinhDaoTao,
    ctdt.MaChuongTrinhDaoTao,
    nn.TenNgoaiNgu AS NgonNguGiangDay,
    knlnn.TenBac AS TrinhDoNgonNguDauVao
FROM NgonNguGiangDay nngd
INNER JOIN ChuongTrinhDaoTao ctdt ON nngd.ChuongTrinhDaoTaoID = ctdt.ID
INNER JOIN DM_NgoaiNgu nn ON nngd.MaNgonNguGiangDay = nn.Ma
LEFT JOIN DM_KhungNangLucNgoaiNgu knlnn ON nngd.MaTrinhDoNgonNguDauVao = knlnn.Ma
WHERE COALESCE(nngd.IsDeleted, FALSE) = FALSE AND COALESCE(ctdt.IsDeleted, FALSE) = FALSE;



COMMIT;

