#!/bin/bash
# =============================================================================
# WordPocket 一键验证脚本（在 macOS + Xcode 上运行）
#
# 用法：
#   chmod +x tools/verify_on_mac.sh
#   ./tools/verify_on_mac.sh
#
# 作用：
#   1. 编译 App（模拟器，不签名）
#   2. 运行单元测试（WordPocketTests）
#   3. 输出结果摘要
# =============================================================================

set -o pipefail

PROJECT="WordPocket.xcodeproj"
SCHEME="WordPocket"
DEVICE="${1:-iPhone 7 Plus}"
DERIVED="build"

echo "=============================================="
echo " WordPocket 验证"
echo " 工程: $PROJECT"
echo " 设备: $DEVICE"
echo "=============================================="

if ! command -v xcodebuild >/dev/null 2>&1; then
    echo "[错误] 未找到 xcodebuild，请在 macOS 且安装 Xcode 的环境下运行。"
    exit 1
fi

echo ""
echo ">>> [1/3] 清理"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" clean >/dev/null 2>&1

echo ">>> [2/3] 编译（模拟器）"
xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -sdk iphonesimulator \
    -configuration Debug \
    -derivedDataPath "$DERIVED" \
    CODE_SIGNING_ALLOWED=NO \
    build 2>&1 | tail -n 25

BUILD_STATUS=${PIPESTATUS[0]}
if [ "$BUILD_STATUS" -ne 0 ]; then
    echo ""
    echo "[失败] 编译未通过，请检查上方输出。"
    exit 1
fi
echo "[通过] 编译成功"

echo ""
echo ">>> [3/3] 单元测试"
xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,name=$DEVICE" \
    -derivedDataPath "$DERIVED" \
    CODE_SIGNING_ALLOWED=NO \
    test 2>&1 | grep -E "Test Suite|Test Case|Executed|passed|failed|error:" | tail -n 60

TEST_STATUS=${PIPESTATUS[0]}

echo ""
echo "=============================================="
if [ "$TEST_STATUS" -eq 0 ]; then
    echo " 结果: 编译通过 + 单元测试通过"
else
    echo " 结果: 编译通过，单元测试存在失败用例（见上方输出）"
fi
echo "=============================================="
echo ""
echo "手动功能验证请对照 docs/功能实现核对表.md 逐项操作。"
