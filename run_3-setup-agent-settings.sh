#! /bin/bash

set +e

# Let pi uses pnpm
if [ ! -f "~/.pi/agent/settings.json" ]; then
  echo "{}" > ~/.pi/agent/settings.json
fi
mise exec jq -- jq '.npmCommand = ["mise", "exec", "pnpm", "--", "pnpm"]' ~/.pi/agent/settings.json > tmp.json && mv tmp.json ~/.pi/agent/settings.json

#
# Install RTK
# 
# https://github.com/rtk-ai/rtk
mise exec rtk -- rtk init --auto-patch -g  # Claude Code/Copilot
mise exec rtk -- rtk init -g --codex   # Codex CLI
mise exec rtk -- rtk init --auto-patch -g --gemini  # Gemini CLI
# Antigravity do not support user scope
mise exec pi -- pi install npm:context-mode  # Context Mode for Pi





#
# Install Context Mode
# 
# https://github.com/mksglu/context-mode/tree/main

# Claude
mise exec claude -- claude plugin marketplace add mksglu/context-mode
mise exec claude -- claude plugin install context-mode@context-mode
if [ ! -f "~/.claude/settings.json" ]; then
  echo "{}" > ~/.claude/settings.json
fi
mise exec jq -- jq '. + {
  "statusLine": {
    "type": "command",
    "command": "context-mode statusline"
  }
}' ~/.claude/settings.json > tmp.json && mv tmp.json ~/.claude/settings.json

# Codex
mise exec codex -- codex plugin marketplace add mksglu/context-mode
if [ ! -f "~/.codex/config.toml" ]; then
  echo "" > ~/.codex/config.toml
fi
mise exec yq -- yq --output-format toml -e '.features.plugin_hooks = true | .features.hooks = true ' ~/.codex/config.toml > tmp.toml && mv tmp.toml ~/.codex/config.toml

# Gemini
if [ ! -f "~/.gemini/settings.json" ]; then
  echo "{}" > ~/.gemini/settings.json
fi
mise exec jq -- jq -s '
  # 객체와 배열을 구분하여 병합하는 재귀 함수 정의
  def smart_merge(a; b):
    reduce (b | keys_unsorted[]) as $k (a;
      if (b[$k] | type) == "object" and (a[$k] | type) == "object" then
        # 둘 다 객체면 내부로 들어가서 다시 병합
        .[$k] = smart_merge(a[$k]; b[$k])
      elif (b[$k] | type) == "array" and (a[$k] | type) == "array" then
        # 둘 다 배열이면 두 배열을 더하고 중복 제거 (unique)
        .[$k] = (a[$k] + b[$k] | unique)
      else
        # 그 외의 경우 (문자열, 숫자 등) 두 번째 파일의 값으로 덮어쓰기
        .[$k] = b[$k]
      end
    );
  
  # 입력된 두 파일(.[0]과 .[1])을 함수에 넣어 실행
  smart_merge(.[0]; .[1])
' $(chezmoi source-path)/gemini-context-mode.json ~/.gemini/settings.json > tmp.json && mv tmp.json ~/.gemini/settings.json

# Antigravity
if [ ! -f "~/.gemini/antigravity/mcp_config.json" ]; then
  echo "{}" > ~/.gemini/antigravity/mcp_config.json
fi
mise exec jq -- jq '.mcpServers."context-mode".command = "context-mode"' ~/.gemini/antigravity/mcp_config.json > tmp.json && mv tmp.json ~/.gemini/antigravity/mcp_config.json

# Pi
mise exec pi -- pi install npm:pi-mcp-adapter  # MCP Adaptor for Pi
mise exec pi -- pi install npm:context-mode
if [ ! -f "~/.pi/agent/mcp.json" ]; then
  echo "{}" > ~/.pi/agent/mcp.json
fi
mise exec jq -- jq '.mcpServers."context-mode".command = "context-mode"' ~/.pi/agent/mcp.json > tmp.json && mv tmp.json ~/.pi/agent/mcp.json
