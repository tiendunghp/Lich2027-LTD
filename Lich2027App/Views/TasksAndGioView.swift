import SwiftUI

/// Tab 3: Công Việc — Lists all monthly Solar appointments/tasks + Lunar ancestor anniversaries (Ngày Giỗ).
struct TasksAndGioView: View {
    @EnvironmentObject var store: AppStore
    @State private var filterMode: Int = 0 // 0 = All, 1 = Solar Tasks, 2 = Lunar Giỗ
    @State private var showAddSheet = false

    @State private var newTitle = ""
    @State private var newKind: EventKind = .solarTask
    @State private var newDay = 30
    @State private var newMonth = 12
    @State private var newYear = 2026
    @State private var newHour = 9
    @State private var newMinute = 0
    @State private var newRepeat: RepeatRule = .none

    private var solarTasks: [CalendarEventItem] {
        store.items.filter { $0.kind == .solarTask }.sorted { ($0.month, $0.day, $0.hour) < ($1.month, $1.day, $1.hour) }
    }

    private var lunarGios: [CalendarEventItem] {
        store.items.filter { $0.kind == .lunarGio }.sorted { ($0.month, $0.day) < ($1.month, $1.day) }
    }

    var body: some View {
        NavigationStack {
            List {
                Picker("Bộ lọc", selection: $filterMode) {
                    Text("Tất cả").tag(0)
                    Text("Công việc (Dương)").tag(1)
                    Text("Ngày giỗ (Âm)").tag(2)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)

                if filterMode == 0 || filterMode == 2 {
                    Section("Ngày Giỗ & Mốc Âm Lịch (Tự quy đổi hàng năm)") {
                        if lunarGios.isEmpty {
                            Text("Chưa có ngày giỗ nào. Nhấn + để thêm.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(lunarGios) { item in
                                let resolved = item.resolvedSolarDate(forYear: 2026)
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.title).font(.headline)
                                        Text("\(item.day)/\(item.month) Âm lịch · Nhắc \(item.timeString)")
                                            .font(.caption)
                                            .foregroundStyle(.red)
                                        if let r = resolved {
                                            Text("Dương lịch năm nay: \(r.day)/\(r.month)/\(r.year)")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: "flame.fill").foregroundStyle(.red)
                                }
                            }
                            .onDelete { offsets in
                                let ids = offsets.map { lunarGios[$0].id }
                                store.items.removeAll { ids.contains($0.id) }
                            }
                        }
                    }
                }

                if filterMode == 0 || filterMode == 1 {
                    Section("Cuộc hẹn & Công việc (Dương lịch)") {
                        if solarTasks.isEmpty {
                            Text("Chưa có công việc nào trong tháng.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(solarTasks) { item in
                                HStack(spacing: 12) {
                                    Button {
                                        if let idx = store.items.firstIndex(where: { $0.id == item.id }) {
                                            store.items[idx].isDone.toggle()
                                        }
                                    } label: {
                                        Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(item.isDone ? .green : .secondary)
                                            .font(.title3)
                                    }
                                    .buttonStyle(.plain)

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.title)
                                            .font(.subheadline.bold())
                                            .strikethrough(item.isDone)
                                        Text("\(item.timeString) · \(item.day)/\(item.month)/\(item.year) · \(item.repeatRule.label)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .onDelete { offsets in
                                let ids = offsets.map { solarTasks[$0].id }
                                store.items.removeAll { ids.contains($0.id) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Công Việc & Ngày Giỗ")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                NavigationStack {
                    Form {
                        Picker("Loại mục", selection: $newKind) {
                            Text("Công việc / Hẹn (Dương)").tag(EventKind.solarTask)
                            Text("Ngày giỗ (Âm lịch)").tag(EventKind.lunarGio)
                        }
                        TextField("Nội dung (VD: Giỗ Ông Nội, Khám răng...)", text: $newTitle)
                        Stepper("Ngày: \(newDay)", value: $newDay, in: 1...31)
                        Stepper("Tháng: \(newMonth)", value: $newMonth, in: 1...12)
                        Stepper("Giờ nhắc: \(String(format: "%02d:%02d", newHour, newMinute))", value: $newHour, in: 0...23)
                        Picker("Lặp lại", selection: $newRepeat) {
                            ForEach(RepeatRule.allCases, id: \.self) { rule in
                                Text(rule.label).tag(rule)
                            }
                        }
                    }
                    .navigationTitle("Thêm mới")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Hủy") { showAddSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Lưu") {
                                guard !newTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                                let item = CalendarEventItem(
                                    title: newTitle.trimmingCharacters(in: .whitespaces),
                                    kind: newKind,
                                    isLunarDate: newKind == .lunarGio,
                                    day: newDay,
                                    month: newMonth,
                                    year: newYear,
                                    hour: newHour,
                                    minute: newMinute,
                                    repeatRule: newKind == .lunarGio ? .yearlyLunar : newRepeat
                                )
                                store.items.append(item)
                                newTitle = ""
                                showAddSheet = false
                            }
                        }
                    }
                }
            }
        }
    }
}
