# Paddle Debug Agent - 命令定义文件

# 列出所有可用的命令
default:
    @just --list

# ════════════════════════════════════════════════════════════════════════════
# 安装与设置
# ════════════════════════════════════════════════════════════════════════════

# 安装所有依赖
setup:
    curl -LsSf https://astral.sh/uv/install.sh | sh
    curl -fsSL https://bun.sh/install | bash
    eval "$(wget -O- https://get.x-cmd.com)"
    x env use gh

    # 安装 AI coding agent
    bun install -g opencode-ai
    bun install -g ocx
    bun install -g repomix

    # 安装系统 skills
    bunx skills add anthropics/skills -g -y --skill skill-creator
    bunx skills add yamadashy/repomix -g -y --skill repomix-explorer

    @echo "Setup complete! Run 'just setup-repos <username>' to clone Paddle repos."

# 从 roles/ 适配生成各平台配置
adapt:
    uvx agent-caster cast

# 初始化 Paddle 相关仓库
setup-repos username:
    mkdir -p .pda/repos
    git clone https://github.com/{{ username }}/Paddle.git .pda/repos/Paddle
    git clone https://github.com/{{ username }}/PaddleTest.git .pda/repos/PaddleTest
    @echo "Repos cloned to .pda/repos/"

# ════════════════════════════════════════════════════════════════════════════
# 调试工作流启动
# ════════════════════════════════════════════════════════════════════════════

# 启动完整调试流程
debug-start bug_description repro_info tool="opencode":
    #!/usr/bin/env bash
    set -euo pipefail

    just adapt
    bunx skills update 2>/dev/null || true

    PDA_ROOT=$(pwd)

    PADDLE_PATH="${PADDLE_PATH:=.pda/repos/Paddle}"
    PADDLETEST_PATH="${PADDLETEST_PATH:=.pda/repos/PaddleTest}"

    # 转换为绝对路径
    if [ -d "$PADDLE_PATH" ]; then
        PADDLE_PATH="$(cd "$PADDLE_PATH" && pwd)"
    fi
    if [ -d "$PADDLETEST_PATH" ]; then
        PADDLETEST_PATH="$(cd "$PADDLETEST_PATH" && pwd)"
    fi

    echo "PADDLE_PATH: $PADDLE_PATH"
    echo "PADDLETEST_PATH: $PADDLETEST_PATH"

    # 创建工作目录
    mkdir -p .pda/sessions
    mkdir -p .pda/worktree

    # 设置虚拟环境
    VENV_PATH="$PDA_ROOT/.pda/venv"
    if [ ! -d "$VENV_PATH" ]; then
        echo "Creating virtual environment..."
        uv venv --no-project --relocatable --seed "$VENV_PATH"
    fi

    AGENT="debug-orchestrator"
    PROMPT="Start debugging workflow. \
        Bug description: {{ bug_description }}. \
        Reproduction info: {{ repro_info }}. \
        Inputs: paddle_path=$PADDLE_PATH, \
        paddletest_path=$PADDLETEST_PATH, \
        venv_path=$VENV_PATH"

    just _launch-agent "{{ tool }}" "$AGENT" "$PROMPT"

# 仅分析模式（不修复）
analysis-start bug_description repro_info tool="opencode":
    #!/usr/bin/env bash
    set -euo pipefail

    just adapt
    bunx skills update 2>/dev/null || true

    PDA_ROOT=$(pwd)

    PADDLE_PATH="${PADDLE_PATH:=.pda/repos/Paddle}"
    PADDLETEST_PATH="${PADDLETEST_PATH:=.pda/repos/PaddleTest}"

    if [ -d "$PADDLE_PATH" ]; then
        PADDLE_PATH="$(cd "$PADDLE_PATH" && pwd)"
    fi
    if [ -d "$PADDLETEST_PATH" ]; then
        PADDLETEST_PATH="$(cd "$PADDLETEST_PATH" && pwd)"
    fi

    echo "PADDLE_PATH: $PADDLE_PATH"
    echo "PADDLETEST_PATH: $PADDLETEST_PATH"

    mkdir -p .pda/sessions

    VENV_PATH="$PDA_ROOT/.pda/venv"
    if [ ! -d "$VENV_PATH" ]; then
        uv venv --no-project --relocatable --seed "$VENV_PATH"
    fi

    AGENT="debug-analysis"
    PROMPT="Start ANALYSIS-ONLY (read-only) debugging session. \
        Bug description: {{ bug_description }}. \
        Reproduction info: {{ repro_info }}. \
        Inputs: paddle_path=$PADDLE_PATH, \
        paddletest_path=$PADDLETEST_PATH, \
        venv_path=$VENV_PATH. \
        Note: This session is for analysis only. Do NOT modify any code."

    just _launch-agent "{{ tool }}" "$AGENT" "$PROMPT"

# ════════════════════════════════════════════════════════════════════════════
# 内部命令（以 _ 开头）
# ════════════════════════════════════════════════════════════════════════════

# 根据 tool 类型启动 agent
_launch-agent tool agent prompt:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Launching agent '{{ agent }}' with tool '{{ tool }}'..."
    case "{{ tool }}" in
        opencode)
            opencode --agent "{{ agent }}" --prompt "{{ prompt }}"
            ;;
        claude|ducc)
            {{ tool }} --agent "{{ agent }}" "{{ prompt }}"
            ;;
        *)
            echo "Error: unsupported tool '{{ tool }}'. Use 'opencode', 'claude', or 'ducc'."
            exit 1
            ;;
    esac

# ════════════════════════════════════════════════════════════════════════════
# Agentic Commands - 供智能体使用的命令
#
# 约定: 只有以 "agentic-" 为前缀的命令可以被智能体调用
# ════════════════════════════════════════════════════════════════════════════

# 创建/更新虚拟环境
agentic-venv-setup VENV_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    if [ ! -d "{{ VENV_PATH }}" ]; then
        uv venv --no-project --relocatable --seed "{{ VENV_PATH }}"
    fi
    cd "{{ VENV_PATH }}/.."
    uv pip install paddlepaddle-gpu numpy pytest func_timeout pyyaml
    echo "Virtual environment ready at {{ VENV_PATH }}"

# 运行复现脚本
agentic-run-repro VENV_PATH SCRIPT_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Running reproduction script: {{ SCRIPT_PATH }}"
    cd "{{ VENV_PATH }}/.."
    source "{{ VENV_PATH }}/bin/activate"
    python "{{ SCRIPT_PATH }}" 2>&1 || true
    echo "---"
    echo "Reproduction script completed."

# 构建 Paddle（增量编译）
agentic-paddle-build PADDLE_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Building Paddle..."
    cd "{{ PADDLE_PATH }}"
    if [ ! -d "build" ]; then
        mkdir build
        cd build
        cmake .. -DPADDLE_VERSION=0.0.0 \
            -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
            -DPY_VERSION=3.10 \
            -DCUDA_ARCH_NAME=Auto \
            -DWITH_GPU=ON \
            -DWITH_DISTRIBUTE=OFF \
            -DWITH_UNITY_BUILD=OFF \
            -DWITH_TESTING=OFF \
            -DCMAKE_BUILD_TYPE=Release \
            -GNinja
    else
        cd build
    fi
    ninja -j$(nproc)
    echo "Build completed."

# 安装 Paddle 到虚拟环境
agentic-paddle-install VENV_PATH PADDLE_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Installing Paddle to venv..."
    cd "{{ VENV_PATH }}/.."
    uv pip install "{{ PADDLE_PATH }}/build/python/dist/"*.whl --no-deps --force-reinstall
    echo "Paddle installed successfully."

# 构建并安装 Paddle
agentic-paddle-build-and-install VENV_PATH PADDLE_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    just agentic-paddle-build "{{ PADDLE_PATH }}"
    just agentic-paddle-install "{{ VENV_PATH }}" "{{ PADDLE_PATH }}"

# 运行 Paddle 单元测试
agentic-run-unittest VENV_PATH PADDLE_PATH TEST_FILE:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Running unittest: {{ TEST_FILE }}"
    cd "{{ PADDLE_PATH }}"
    source "{{ VENV_PATH }}/bin/activate"
    python "{{ TEST_FILE }}" 2>&1
    echo "---"
    echo "Unittest completed."

# 运行 pytest 测试
agentic-run-pytest VENV_PATH TEST_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Running pytest: {{ TEST_PATH }}"
    source "{{ VENV_PATH }}/bin/activate"
    python -m pytest "{{ TEST_PATH }}" -v 2>&1
    echo "---"
    echo "Pytest completed."

# 运行 PaddleTest 测试
agentic-run-paddletest VENV_PATH PADDLETEST_PATH TEST_FILE:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Running PaddleTest: {{ TEST_FILE }}"
    cd "{{ PADDLETEST_PATH }}"
    source "{{ VENV_PATH }}/bin/activate"
    python -m pytest "{{ TEST_FILE }}" -v 2>&1
    echo "---"
    echo "PaddleTest completed."

# Git 提交修改
agentic-git-commit PADDLE_PATH MESSAGE:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{ PADDLE_PATH }}"
    git add -A
    git commit -m "[PDA] {{ MESSAGE }}"
    echo "Committed: [PDA] {{ MESSAGE }}"

# 创建复现脚本
agentic-create-repro-script SESSION_DIR SCRIPT_CONTENT:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "{{ SESSION_DIR }}"
    cat > "{{ SESSION_DIR }}/repro.py" << 'SCRIPT'
    {{ SCRIPT_CONTENT }}
    SCRIPT
    echo "Reproduction script created at {{ SESSION_DIR }}/repro.py"

# 获取错误堆栈信息
agentic-get-traceback VENV_PATH SCRIPT_PATH:
    #!/usr/bin/env bash
    set -euo pipefail
    source "{{ VENV_PATH }}/bin/activate"
    python "{{ SCRIPT_PATH }}" 2>&1 | tail -100