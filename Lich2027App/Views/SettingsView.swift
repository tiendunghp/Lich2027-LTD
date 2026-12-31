import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var exportDocument: LichBackupDocument?
    @State private var restorePreview: (newGio: Int, newTasks: Int, incoming: [CalendarEventItem])?
    @State private var statusBanner: String?

    var body: some View {
        NavigationStack {
            Form {
                if let msg = statusBanner {
                    Section {
                        Text(msg)
                            .font(.caption.bold())
                            .foregroundStyle(.green)
                    }
                }

                // 1. Theme Selection
                Section("Giao diện (Theme)") {
                    Picker("Chủ đề hiển thị", selection: $store.theme) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.displayName).tag(theme)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                // 2. Album Background & Hai Phong Gallery
                Section("Ảnh nền lịch (Album & TP. Hải Phòng)") {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label("Chọn ảnh từ Album điện thoại", systemImage: "photo.on.rectangle.angled")
                    }
                    .onChange(of: selectedPhotoItem) { _, newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                store.saveAlbumPhoto(data)
                                statusBanner = "Đã áp dụng ảnh từ Album làm nền lịch!"
                            }
                        }
                    }

                    if store.customAlbumImageData != nil {
                        Button("Bỏ ảnh Album (dùng bộ ảnh Hải Phòng)", role: .destructive) {
                            store.clearAlbumPhoto()
                            statusBanner = "Đã quay về bộ ảnh TP. Hải Phòng."
                        }
                    }

                    Picker("Địa danh Hải Phòng mặc định", selection: $store.selectedLandmarkIndex) {
                        ForEach(Array(HaiPhongGallery.landmarks.enumerated()), id: \.offset) { idx, item in
                            Text(item.name).tag(idx)
                        }
                    }
                }

                // 3. Home Screen & Dynamic Icon Formats
                Section("Màn Hình Chính & Icon Theo Ngày") {
                    Picker("Định dạng Widget Màn Hình Chính", selection: $store.homeWidgetFormat) {
                        ForEach(HomeWidgetFormat.allCases) { fmt in
                            Text(fmt.displayName).tag(fmt)
                        }
                    }
                    Picker("Định dạng Icon App", selection: $store.iconFormat) {
                        ForEach(AppIconFormat.allCases) { fmt in
                            Text(fmt.displayName).tag(fmt)
                        }
                    }
                    Toggle("Hiển thị ngày Âm trên Icon (tắt = ngày Dương)", isOn: $store.dynamicIconShowLunar)
                }

                // 4. Backup & Merge Restore (.lich JSON)
                Section("Đổi máy khỏi lo (Sao lưu & Khôi phục)") {
                    Button {
                        if let data = try? store.exportBackupData() {
                            exportDocument = LichBackupDocument(data: data)
                            showExporter = true
                        }
                    } label: {
                        Label("Sao lưu ra file (.lich)", systemImage: "square.and.arrow.up")
                    }

                    Button {
                        showImporter = true
                    } label: {
                        Label("Khôi phục từ file (Gộp, không xóa dữ liệu cũ)", systemImage: "square.and.arrow.down")
                    }
                }

                Section("Thông tin ứng dụng") {
                    LabeledContent("Tên ứng dụng", value: "Lịch Bloc Hải Phòng 2027 - Lê Tiến Dũng")
                    LabeledContent("Phiên bản", value: "v1.0")
                    LabeledContent("Chuẩn Âm lịch", value: "Việt Nam GMT+7 (1900–2100)")
                }
            }
            .navigationTitle("Tùy Chọn")
            .fileExporter(
                isPresented: $showExporter,
                document: exportDocument,
                contentType: .json,
                defaultFilename: "Lich2027-LTD-Backup.lich"
            ) { result in
                if case .success = result {
                    statusBanner = "Đã lưu file sao lưu thành công!"
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json, .data]) { result in
                if case .success(let url) = result,
                   url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    if let data = try? Data(contentsOf: url),
                       let preview = try? store.previewRestore(from: data) {
                        restorePreview = preview
                    }
                }
            }
            .alert("Xác nhận khôi phục gộp", isPresented: Binding(get: { restorePreview != nil }, set: { if !$0 { restorePreview = nil } })) {
                Button("Khôi phục") {
                    if let incoming = restorePreview?.incoming {
                        store.mergeRestore(incoming)
                        statusBanner = "Đã khôi phục gộp \(incoming.count) mục mới (giữ nguyên dữ liệu cũ)."
                    }
                    restorePreview = nil
                }
                Button("Hủy", role: .cancel) { restorePreview = nil }
            } message: {
                if let p = restorePreview {
                    Text("Bản sao lưu có \(p.newGio) ngày giỗ mới và \(p.newTasks) công việc mới. Khôi phục chỉ thêm mục còn thiếu, không xóa dữ liệu đang có.")
                }
            }
        }
    }
}

struct LichBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
