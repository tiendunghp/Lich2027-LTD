import Foundation

public struct HaiPhongLandmark: Identifiable {
    public let id: String
    public let name: String
    public let district: String
    public let imageName: String
    public let story: String
    public let accentHex: String
}

public struct TetWallpaper: Identifiable {
    public let id: String
    public let name: String
    public let imageName: String
}

/// 100% Hai Phong default photo gallery (zero author names) + Tet 2027 Lock Screen wallpapers.
public enum HaiPhongGallery {
    public static let landmarks: [HaiPhongLandmark] = [
        HaiPhongLandmark(
            id: "nhahatlon",
            name: "Nhà Hát Lớn · Hải Phòng",
            district: "Hồng Bàng",
            imageName: "hp_nhahatlon",
            story: "Biểu tượng kiến trúc cổ kính giữa trung tâm thành phố Cảng, rực rỡ sắc hoa phượng đỏ.",
            accentHex: "#C62828"
        ),
        HaiPhongLandmark(
            id: "hotambac",
            name: "Hồ Tam Bạc · Hải Phòng",
            district: "Hồng Bàng",
            imageName: "hp_hotambac",
            story: "Mặt hồ phẳng lặng soi bóng hàng phượng đỏ và những dãy phố ven sông thanh bình mỗi sớm mai.",
            accentHex: "#B93829"
        ),
        HaiPhongLandmark(
            id: "lanha",
            name: "Vịnh Lan Hạ – Cát Bà · Hải Phòng",
            district: "Cát Hải",
            imageName: "hp_lanha",
            story: "Hơn 400 hòn đảo đá vôi xanh thẳm soi bóng xuống làn nước ngọc bích đảo Cát Bà.",
            accentHex: "#0E7C7B"
        ),
        HaiPhongLandmark(
            id: "cauhoangvanthu",
            name: "Cầu Hoàng Văn Thụ · Hải Phòng",
            district: "Sông Cấm",
            imageName: "hp_cauhoangvanthu",
            story: "Dáng cầu cánh chim biển bắc qua sông Cấm, rực sáng sắc vàng chiều hoàng hôn đất Cảng.",
            accentHex: "#C27A0E"
        ),
        HaiPhongLandmark(
            id: "caubinh",
            name: "Cầu Bính · Hải Phòng",
            district: "Sông Cấm",
            imageName: "hp_caubinh",
            story: "Cây cầu dây văng biểu tượng nối trung tâm thành phố Cảng với Thủy Nguyên lung linh lúc hoàng hôn.",
            accentHex: "#284B8C"
        ),
        HaiPhongLandmark(
            id: "hondau",
            name: "Hải Đăng Hòn Dấu · Đồ Sơn",
            district: "Đồ Sơn",
            imageName: "hp_hondau",
            story: "Ngọn hải đăng cổ hơn trăm năm tuổi giữa rừng thông nguyên sinh soi sáng vùng biển Đồ Sơn.",
            accentHex: "#1B5E9E"
        )
    ]

    public static let tetWallpapers: [TetWallpaper] = [
        TetWallpaper(id: "hoadao", name: "Tết 2027 · Hoa Đào & Dê Vàng", imageName: "tet2027_hoadao_goat"),
        TetWallpaper(id: "hoamai", name: "Tết 2027 · Hoa Mai & Lồng Đèn", imageName: "tet2027_hoamai_tet"),
        TetWallpaper(id: "dongho", name: "Tết 2027 · Đông Hồ Dê Vàng", imageName: "tet2027_dongho_goat"),
        TetWallpaper(id: "gold3d", name: "Tết 2027 · 3D Dê Vàng Ánh Kim", imageName: "tet2027_3dgold_goat")
    ]
}
