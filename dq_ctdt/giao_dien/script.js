
let errorData = [];


// Đọc và phân tích nội dung CSV
function parseCSV(text) {
    text = text.replace(/^\uFEFF/, "");

    const rows = [];
    let row = [];
    let value = "";
    let inQuotes = false;

    for (let i = 0; i < text.length; i++) {
        const char = text[i];
        const next = text[i + 1];

        if (char === '"') {
            if (inQuotes && next === '"') {
                value += '"';
                i++;
            } else {
                inQuotes = !inQuotes;
            }
        } else if (char === "," && !inQuotes) {
            row.push(value);
            value = "";
        } else if ((char === "\n" || char === "\r") && !inQuotes) {
            if (char === "\r" && next === "\n") i++;

            row.push(value);

            if (row.some(cell => cell.trim() !== "")) {
                rows.push(row);
            }

            row = [];
            value = "";
        } else {
            value += char;
        }
    }

    if (value !== "" || row.length > 0) {
        row.push(value);

        if (row.some(cell => cell.trim() !== "")) {
            rows.push(row);
        }
    }

    // Không có dòng tiêu đề
    if (rows.length === 0) {
        return { headers: [], data: [] };
    }

    const headers = rows[0].map(h => h.trim());

    // Chỉ có tiêu đề vẫn là CSV hợp lệ
    const data = rows.slice(1).map(cells => {
        const item = {};

        headers.forEach((header, index) => {
            item[header] = (cells[index] || "").trim();
        });

        return item;
    });

    return { headers, data };
}

// Chọn file CSV
document.getElementById("csvFile").addEventListener("change", function(event) {
    const file = event.target.files[0];

    if (!file) return;

    if (!file.name.toLowerCase().endsWith(".csv")) {
        alert("Vui lòng chọn file CSV!");
        return;
    }

    const reader = new FileReader();

    reader.onload = function(e) {
        try {
            
		const result = parseCSV(e.target.result);

		const requiredColumns = [
		    "bang",
		    "khoa_nghiep_vu",
		    "nhom_luat",
		    "muc",
		    "don_vi",
		    "mo_ta"
		];

		// Kiểm tra cấu trúc cột
		if (
 		   	!requiredColumns.every(column =>
		        result.headers.includes(column)
		    )
		) {
		    alert("File CSV không đúng cấu trúc báo cáo lỗi!");
		    return;
		}

	    // Nhận dữ liệu, kể cả khi không có lỗi
	    errorData = result.data;


            // Tạo lại danh sách lọc
            document.getElementById("unitFilter").value = "";
            document.getElementById("levelFilter").value = "";

            updateDashboard();

        } catch (error) {
            alert("Không thể đọc file CSV: " + error.message);
        }
    };

    reader.onerror = function() {
        alert("Có lỗi khi đọc file CSV!");
    };

    reader.readAsText(file, "UTF-8");
});

// Cập nhật toàn bộ giao diện
function updateDashboard() {
    updateStatistics();
    updatePackageStatus();
    updateUnitFilter();
    updateSummary();
    renderErrorTable();
}

// Thống kê số lượng lỗi
function updateStatistics() {
    const total = errorData.length;

    const blocked = errorData.filter(
        item => item.muc === "chan"
    ).length;

    const warnings = errorData.filter(
        item => item.muc === "canh_bao"
    ).length;

    document.getElementById("totalErrors").textContent = total;
    document.getElementById("blockErrors").textContent = blocked;
    document.getElementById("warningErrors").textContent = warnings;
}

// Trạng thái đóng gói FR-09, FR-10
function updatePackageStatus() {
    const blocked = errorData.some(
        item => item.muc === "chan"
    );

    const section = document.getElementById("statusSection");
    const status = document.getElementById("packageStatus");

    if (blocked) {
        section.classList.remove("allowed");

        status.textContent =
            "BỊ CHẶN ĐÓNG GÓI - Phát hiện lỗi mức chặn.";
    } else {
        section.classList.add("allowed");

        status.textContent =
            "ĐƯỢC PHÉP ĐÓNG GÓI - Không phát hiện lỗi mức chặn.";
    }
}

// Tạo danh sách đơn vị cho bộ lọc
function updateUnitFilter() {
    const select = document.getElementById("unitFilter");
    const currentValue = select.value;

    const units = [...new Set(
        errorData.map(item => item.don_vi)
    )].sort();

    select.innerHTML = '<option value="">Tất cả đơn vị</option>';

    units.forEach(unit => {
        const option = document.createElement("option");
        option.value = unit;
        option.textContent = unit;
        select.appendChild(option);
    });

    select.value = currentValue;
}

// Tổng hợp đơn vị × mức - FR-08
function updateSummary() {
    const summary = {};

    errorData.forEach(item => {
        const unit = item.don_vi;

        if (!summary[unit]) {
            summary[unit] = {
                chan: 0,
                canh_bao: 0
            };
        }

        if (item.muc === "chan") {
            summary[unit].chan++;
        }

        if (item.muc === "canh_bao") {
            summary[unit].canh_bao++;
        }
    });

    const tbody = document.getElementById("summaryTable");
    tbody.innerHTML = "";

    const units = Object.keys(summary).sort();

    if (units.length === 0) {
        tbody.innerHTML =
            '<tr><td colspan="4">Không phát hiện lỗi nào</td></tr>';
        return;
    }

    units.forEach(unit => {
        const blocked = summary[unit].chan;
        const warnings = summary[unit].canh_bao;

        const tr = document.createElement("tr");

        [unit, blocked, warnings, blocked + warnings].forEach(value => {
            const td = document.createElement("td");
            td.textContent = value;
            tr.appendChild(td);
        });

        tbody.appendChild(tr);
    });
}

// Lọc dữ liệu
function getFilteredData() {
    const unit = document.getElementById("unitFilter").value;
    const level = document.getElementById("levelFilter").value;

    return errorData.filter(item => {
        const matchUnit = !unit || item.don_vi === unit;
        const matchLevel = !level || item.muc === level;

        return matchUnit && matchLevel;
    });
}

// Hiển thị bảng chi tiết lỗi
function renderErrorTable() {
    const tbody = document.getElementById("errorTable");
    const filteredData = getFilteredData();

    tbody.innerHTML = "";

    if (filteredData.length === 0) {
        const message = errorData.length === 0
        	? "Không phát hiện lỗi nào trong dữ liệu kiểm tra."
        	: "Không tìm thấy lỗi phù hợp.";

    	tbody.innerHTML =
        	`<tr><td colspan="6">${message}</td></tr>`;
    	return;
    }

    filteredData.forEach(item => {
        const tr = document.createElement("tr");

        const fields = [
            item.bang,
            item.nhom_luat,
            item.muc === "chan" ? "Chặn" : "Cảnh báo",
            item.don_vi,
            item.khoa_nghiep_vu,
            item.mo_ta
        ];

        fields.forEach((value, index) => {
            const td = document.createElement("td");
            td.textContent = value;

            if (index === 2) {
                td.className = item.muc === "chan"
                    ? "level-chan"
                    : "level-canh_bao";
            }

            tr.appendChild(td);
        });

        tbody.appendChild(tr);
    });
}

// Thay đổi bộ lọc
document.getElementById("unitFilter").addEventListener(
    "change", renderErrorTable
);

document.getElementById("levelFilter").addEventListener(
    "change", renderErrorTable
);

// Xuất CSV
document.getElementById("exportBtn").addEventListener("click", function() {
    const data = getFilteredData();

    if (data.length === 0) {
        alert("Không có dữ liệu để xuất!");
        return;
    }

    const headers = [
        "bang",
        "khoa_nghiep_vu",
        "nhom_luat",
        "muc",
        "don_vi",
        "mo_ta"
    ];

    const escapeCSV = value =>
        '"' + String(value ?? "").replace(/"/g, '""') + '"';

    const csv = [
        headers.join(","),
        ...data.map(item =>
            headers.map(header => escapeCSV(item[header])).join(",")
        )
    ].join("\r\n");

    const blob = new Blob(
        ["\uFEFF" + csv],
        { type: "text/csv;charset=utf-8;" }
    );

    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");

    link.href = url;
    link.download = "bao_cao_loi_xuat.csv";
    link.click();

    URL.revokeObjectURL(url);
});
