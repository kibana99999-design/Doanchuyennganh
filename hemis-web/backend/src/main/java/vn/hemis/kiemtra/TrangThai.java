package vn.hemis.kiemtra;

/** Kết quả chạy dq.py, phân loại giống phan_loai() trong dong_goi.py. */
public enum TrangThai {
    DUOC_PHEP,   // thoát 0 và có dòng "DUOC PHEP DONG GOI"
    BI_CHAN,     // thoát 1 và có dòng "BI CHAN DONG GOI"
    LOI_CHAY     // mọi trường hợp còn lại: không được coi là sạch
}
