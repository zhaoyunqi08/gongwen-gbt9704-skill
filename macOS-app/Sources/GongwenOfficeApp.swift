import SwiftUI
import AppKit
import UniformTypeIdentifiers

@main
struct GongwenOfficeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 900, minHeight: 720)
        }
        .windowResizability(.contentSize)
    }
}

struct MaterialType: Identifiable, Hashable {
    let id: String
    let title: String
    let format: String
    let prompt: String

    static let all: [MaterialType] = [
        .init(id: "notice", title: "通知", format: "ordinary", prompt: "请根据已确认的信息起草通知。\n\n一、通知对象\n\n二、具体事项\n\n三、工作要求\n\n四、报送要求"),
        .init(id: "request", title: "请示", format: "ordinary", prompt: "请根据已确认的信息起草请示。\n\n一、请示缘由\n\n二、请示事项\n\n妥否，请批示。"),
        .init(id: "report", title: "报告", format: "ordinary", prompt: "请根据已确认的信息起草报告。\n\n一、总体情况\n\n二、主要工作及成效\n\n三、存在问题\n\n四、下一步工作"),
        .init(id: "minutes", title: "会议纪要", format: "minutes", prompt: "会议时间：\n会议地点：\n主持人：\n出席人员：\n列席人员：\n\n一、会议议题\n\n二、讨论情况\n\n三、会议明确事项\n\n四、任务分工及完成时限"),
        .init(id: "summary", title: "工作总结", format: "ordinary", prompt: "总结周期：\n\n一、总体情况\n\n二、主要工作及成效\n\n三、存在问题和不足\n\n四、下一步工作安排"),
        .init(id: "plan", title: "实施方案", format: "ordinary", prompt: "一、总体要求\n\n二、主要任务\n\n三、实施步骤和时间安排\n\n四、责任分工\n\n五、保障措施"),
        .init(id: "other", title: "其他材料", format: "ordinary", prompt: "请在此输入或粘贴材料正文。")
    ]
}

struct ContentView: View {
    @AppStorage("repositoryPath") private var repositoryPath = ""
    @State private var selectedType = MaterialType.all[0]
    @State private var title = ""
    @State private var mainRecipient = ""
    @State private var bodyText = MaterialType.all[0].prompt
    @State private var status = "请选择项目文件夹，然后填写材料内容。"
    @State private var isWorking = false
    @State private var lastOutput = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("机关事业单位综合办公").font(.system(size: 25, weight: .bold))
                    Text("本地 DOCX 制作工具 · 第一版").foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "doc.text.fill").font(.system(size: 34)).foregroundStyle(.blue)
            }

            GroupBox("项目目录") {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(repositoryPath.isEmpty ? "尚未选择公文工具项目目录" : repositoryPath)
                            .font(.system(size: 12, design: .monospaced))
                            .lineLimit(2)
                            .textSelection(.enabled)
                        Text("请选择已下载并解压的 gongwen-gbt9704-skill 文件夹")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("选择文件夹…", action: chooseRepository)
                }
                .padding(.vertical, 4)
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("材料类型").font(.headline)
                    Picker("材料类型", selection: $selectedType) {
                        ForEach(MaterialType.all) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 190)
                    .onChange(of: selectedType) { newValue in
                        bodyText = newValue.prompt
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("材料标题").font(.headline)
                    TextField("请输入标题", text: $title)
                        .textFieldStyle(.roundedBorder)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("主送对象（选填）").font(.headline)
                TextField("例如：各科室、各直属单位", text: $mainRecipient)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("正文内容").font(.headline)
                Spacer()
                Button("清空正文") { bodyText = "" }
                Button("恢复本类模板") { bodyText = selectedType.prompt }
            }
            TextEditor(text: $bodyText)
                .font(.system(size: 14))
                .frame(minHeight: 280)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.25)))

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(status).font(.callout).foregroundStyle(.secondary).lineLimit(3)
                    if !lastOutput.isEmpty {
                        Text(lastOutput).font(.caption).foregroundStyle(.green).lineLimit(1)
                    }
                }
                Spacer()
                Button {
                    generateDocument()
                } label: {
                    if isWorking {
                        ProgressView().controlSize(.small)
                        Text("正在生成…")
                    } else {
                        Label("生成并检查 Word 文档", systemImage: "doc.badge.gearshape")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isWorking || repositoryPath.isEmpty || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Divider()
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lock.shield").foregroundStyle(.secondary)
                Text("本工具在本机调用项目中的 Node.js 排版程序，不会自动上传材料、发送文件或添加红头。正式发文、红头版式及涉密材料处理仍须遵守单位审批和保密要求。第一版输出 DOCX；PDF、AI 联网起草和单位模板管理将在后续版本开发。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(22)
    }

    private func chooseRepository() {
        let panel = NSOpenPanel()
        panel.title = "选择公文工具项目文件夹"
        panel.message = "请选择包含 scripts/generate_gongwen_docx.mjs 的项目根目录"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            let generator = url.appendingPathComponent("scripts/generate_gongwen_docx.mjs")
            let verifier = url.appendingPathComponent("scripts/verify_gongwen_docx.mjs")
            guard FileManager.default.fileExists(atPath: generator.path),
                  FileManager.default.fileExists(atPath: verifier.path) else {
                status = "所选文件夹不正确：未找到生成器或校验器。"
                return
            }
            repositoryPath = url.path
            status = "项目目录已就绪。"
        }
    }

    private func generateDocument() {
        let save = NSSavePanel()
        save.title = "保存 Word 文档"
        save.nameFieldStringValue = (title.isEmpty ? "办公材料" : title) + ".docx"
        save.allowedContentTypes = [.init(filenameExtension: "docx")!]
        save.canCreateDirectories = true
        guard save.runModal() == .OK, let outputURL = save.url else { return }

        isWorking = true
        status = "正在生成 DOCX，并运行版式校验…"
        lastOutput = ""
        let root = URL(fileURLWithPath: repositoryPath)
        let titleValue = title
        let recipientValue = mainRecipient
        let contentValue = bodyText
        let formatValue = selectedType.format

        Task.detached(priority: .userInitiated) {
            do {
                let tempURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent("gongwen-\(UUID().uuidString).md")
                try contentValue.write(to: tempURL, atomically: true, encoding: .utf8)
                defer { try? FileManager.default.removeItem(at: tempURL) }

                let node = try Self.findNode()
                let generator = root.appendingPathComponent("scripts/generate_gongwen_docx.mjs")
                var args = [generator.path, "--input", tempURL.path, "--output", outputURL.path,
                            "--format", formatValue, "--title", titleValue]
                if !recipientValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    args += ["--to", recipientValue]
                }
                let generated = try Self.run(node, args, currentDirectory: root)
                let verifier = root.appendingPathComponent("scripts/verify_gongwen_docx.mjs")
                let verified = try Self.run(node, [verifier.path, "--input", outputURL.path,
                                                    "--profile", formatValue], currentDirectory: root)
                await MainActor.run {
                    isWorking = false
                    let lines = (generated + "\n" + verified).components(separatedBy: .newlines)
                    let summary = lines.first(where: { $0.contains("Verification passed") }) ?? "生成与自动校验已完成"
                    status = summary + "；请再用 Word/WPS 检查分页和字体。"
                    lastOutput = outputURL.path
                    NSWorkspace.shared.activateFileViewerSelecting([outputURL])
                }
                _ = generated
                _ = verified
            } catch {
                await MainActor.run {
                    isWorking = false
                    status = "处理失败：\(error.localizedDescription)"
                }
            }
        }
    }

    private static func findNode() throws -> URL {
        let candidates = ["/opt/homebrew/bin/node", "/usr/local/bin/node", "/usr/bin/node"]
        if let found = candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) }) {
            return URL(fileURLWithPath: found)
        }
        throw NSError(domain: "GongwenOffice", code: 1,
                      userInfo: [NSLocalizedDescriptionKey: "没有找到 Node.js。请先安装 Node.js，再重新打开本软件。"])
    }

    private static func run(_ executable: URL, _ arguments: [String], currentDirectory: URL) throws -> String {
        let process = Process()
        process.executableURL = executable
        process.arguments = arguments
        process.currentDirectoryURL = currentDirectory
        process.environment = ProcessInfo.processInfo.environment.merging([
            "PATH": "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        ]) { _, new in new }

        let stdout = Pipe()
        let stderr = Pipe()
        process.standardOutput = stdout
        process.standardError = stderr
        try process.run()
        let outData = stdout.fileHandleForReading.readDataToEndOfFile()
        let errData = stderr.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        let out = String(data: outData, encoding: .utf8) ?? ""
        let err = String(data: errData, encoding: .utf8) ?? ""
        guard process.terminationStatus == 0 else {
            throw NSError(domain: "GongwenOffice", code: Int(process.terminationStatus),
                          userInfo: [NSLocalizedDescriptionKey: (err.isEmpty ? out : err).trimmingCharacters(in: .whitespacesAndNewlines)])
        }
        return [out, err].filter { !$0.isEmpty }.joined(separator: "\n")
    }
}
