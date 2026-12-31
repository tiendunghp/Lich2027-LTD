import SwiftUI

struct BlocCalendarView: View {
    @EnvironmentObject var store: AppStore
    @Binding var selectedDate: Date
    @State private var tearOffset: CGFloat = 0
    @State private var tearOpacity: Double = 1

    private var info: DayCalendarInfo {
        VietnameseLunarCalendar.info(for: selectedDate)
    }

    private var landmark: HaiPhongLandmark {
        HaiPhongGallery.landmarks[store.selectedLandmarkIndex % HaiPhongGallery.landmarks.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Tear-off Bloc Card (zero underneath text bleed!)
                    VStack(spacing: 0) {
                        // Top Hai Phong / Album Photo (Zero Author Name)
                        ZStack(alignment: .bottomLeading) {
                            photoBanner
                                .frame(height: 205)
                                .clipped()

                            LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)

                            HStack {
                                Text(store.customAlbumImageData != nil ? "Ảnh từ Album" : landmark.name)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(store.customAlbumImageData != nil ? "Cá nhân" : landmark.district)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(.black.opacity(0.45), in: Capsule())
                                    .foregroundStyle(.white)
                            }
                            .padding(12)
                        }

                        // Color Ribbon
                        HStack {
                            Text(info.weekdayName)
                                .font(.caption.bold())
                            Spacer()
                            Text("Tháng \(info.solar.month) · \(info.solar.year)")
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 3)
                                .background(.white.opacity(0.92), in: Capsule())
                                .foregroundStyle(Color(red: 0.78, green: 0.16, blue: 0.16))
                            Spacer()
                            Text("Chạm xé ↗")
                                .font(.caption.bold())
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color(red: 0.78, green: 0.16, blue: 0.16))

                        // Solar + Lunar Core
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("HẢI PHÒNG")
                                    .font(.caption2.bold())
                                    .foregroundStyle(accentColor)
                                Text(landmark.story)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(4)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(spacing: 4) {
                                Text("\(info.solar.day)")
                                    .font(.system(size: 72, weight: .black, design: .rounded))
                                    .foregroundStyle(accentColor)
                                    .monospacedDigit()
                                Text(info.daysUntilNextTet == 0 ? "MÙNG 1 TẾT \(info.canChiYear.uppercased())" : "CÒN \(info.daysUntilNextTet) NGÀY TẾT")
                                    .font(.system(size: 9.5, weight: .bold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(accentColor.opacity(0.15), in: RoundedRectangle(cornerRadius: 6))
                                    .foregroundStyle(accentColor)
                            }

                            VStack(spacing: 4) {
                                Text("T\(info.lunar.month)\(info.lunar.isLeapMonth ? "N" : "") Âm")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.secondary)
                                Text("\(info.lunar.day)")
                                    .font(.system(size: 34, weight: .black, design: .rounded))
                                    .foregroundStyle(accentColor)
                                    .monospacedDigit()
                                Text(info.canChiDay)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(width: 68)
                        }
                        .padding(14)

                        Divider()

                        // Can Chi · Tiết Khí · Giờ Hoàng Đạo
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Năm \(info.canChiYear) · \(info.solarTerm)")
                                    .font(.caption.bold())
                                Spacer()
                                Text("Chuẩn GMT+7")
                                    .font(.caption2.bold())
                                    .foregroundStyle(accentColor)
                            }
                            Text("Giờ hoàng đạo: \(info.hoangDaoHours)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(14)
                    }
                    .background(cardSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: .black.opacity(0.18), radius: 14, y: 8)
                    .offset(y: tearOffset)
                    .opacity(tearOpacity)
                    .onTapGesture { tearToNextDay() }

                    // Controls
                    HStack(spacing: 12) {
                        Button {
                            selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
                        } label: {
                            Label("Hôm qua", systemImage: "chevron.left")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button {
                            tearToNextDay()
                        } label: {
                            Label("Xé tờ lịch", systemImage: "hand.draw")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.78, green: 0.16, blue: 0.16))
                    }
                }
                .padding()
            }
            .navigationTitle("Lịch Bloc HP 2027")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private var photoBanner: some View {
        if let data = store.customAlbumImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage).resizable().scaledToFill()
        } else if let bundled = UIImage(named: landmark.imageName) {
            Image(uiImage: bundled).resizable().scaledToFill()
        } else {
            LinearGradient(colors: [Color(red: 0.78, green: 0.16, blue: 0.16), Color(red: 0.45, green: 0.08, blue: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    private var accentColor: Color {
        store.theme == .darkRoom ? Color(red: 0.9, green: 0.66, blue: 0.36) : Color(red: 0.78, green: 0.16, blue: 0.16)
    }

    private var cardSurface: some ShapeStyle {
        switch store.theme {
        case .glass: return AnyShapeStyle(.ultraThinMaterial)
        case .darkRoom: return AnyShapeStyle(Color(red: 0.09, green: 0.06, blue: 0.06))
        case .dark: return AnyShapeStyle(Color(red: 0.11, green: 0.12, blue: 0.13))
        case .giayDo: return AnyShapeStyle(Color(red: 0.98, green: 0.96, blue: 0.93))
        case .light: return AnyShapeStyle(Color.white)
        }
    }

    private func tearToNextDay() {
        withAnimation(.easeIn(duration: 0.32)) {
            tearOffset = 180
            tearOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.34) {
            selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
            if store.customAlbumImageData == nil {
                store.selectedLandmarkIndex = (store.selectedLandmarkIndex + 1) % HaiPhongGallery.landmarks.count
            }
            tearOffset = 0
            withAnimation(.easeOut(duration: 0.22)) {
                tearOpacity = 1
            }
        }
    }
}
