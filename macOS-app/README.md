# Mac 桌面版（预览版）

这是原公文排版 Skill 的本地 SwiftUI 桌面入口。它复用仓库根目录的 DOCX 生成器和校验器，不复制或改写排版核心。

## 当前能力
- 中文界面，通知、请示、报告、会议纪要、工作总结、实施方案、其他材料入口。
- 编辑标题、主送对象和 Markdown 正文。
- 在本机调用 Node.js 生成 DOCX。
- 自动调用原项目校验器。
- 不自动联网、不上传材料、不自动发送、不生成红头。

## 环境
- macOS 13 或更高版本
- Xcode Command Line Tools（提供 swiftc）
- Node.js（推荐通过 Homebrew 安装）
- 项目原有 scripts/generate_gongwen_docx.mjs 和 scripts/verify_gongwen_docx.mjs

## 构建
在项目根目录运行：

```bash
bash macOS-app/build-app.sh
open macOS-app/build/GongwenOffice.app
```

首次打开后点击“选择文件夹…”，选择本仓库项目根目录。之后填写标题和正文，点击“生成并检查 Word 文档”。

## 边界
- 第一版输出 DOCX；PDF 导出、单位模板库、批量处理、AI 服务接入和正式红头审批流程尚未实现。
- 会议纪要走项目的 `minutes` 排版分支；其他材料默认 `ordinary`。
- 正式发文版式暂不开放，避免误将内部材料套用红头。
- 版式校验通过不代表内容事实、政策或审批流程已获确认；仍需人工复核。
