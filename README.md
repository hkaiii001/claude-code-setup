# Claude Code Setup

One-script replication of my Claude Code environment: plugins, skills, agents, permissions, and dev tools.

## What's Included

### Plugins (20)
- **claude-hud** - Real-time statusline dashboard
- **skill-creator** - Interactive skill builder
- **document-skills** - PDF, DOCX, PPTX, XLSX manipulation
- **frontend-design** - Production-grade frontend interfaces
- **code-simplifier** - Code clarity agent
- **ralph-loop** - Autonomous TDD development loops
- **superpowers** - Planning, debugging, code review workflows
- **swiftui-expert** - SwiftUI best practices
- **liquid-glass** - Apple Liquid Glass design system (iOS 26+)
- **apple-platform-build-tools** - Xcode build, test, archive
- **voltagent-\*** (10) - 130+ specialized subagents

### Manual Skills (34)
Apple platform full-stack: iOS, macOS, SwiftUI, Swift, watchOS, visionOS, CoreML, MapKit, SwiftData, and more.

### Tools
- tmux, Rust/Cargo, recon (agent dashboard)

## Usage

```bash
# On the new machine (macOS with Homebrew):
bash setup-clone.sh
```

The script auto-installs system tools and manual skills. After it finishes, open Claude Code and run the printed `/plugin` commands to install all 20 plugins.
