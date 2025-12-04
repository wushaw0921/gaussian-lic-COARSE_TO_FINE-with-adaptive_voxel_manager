#!/bin/bash

# AdaptiveVoxelManager 性能诊断脚本

echo "🔍 AdaptiveVoxelManager 性能诊断"
echo "=================================="

# 设置颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查配置文件
CONFIG_FILE="config/fastlivo.yaml"

echo -e "${BLUE}📋 检查当前配置...${NC}"

if [ -f "$CONFIG_FILE" ]; then
    echo -e "  ${GREEN}✓${NC} 找到配置文件: $CONFIG_FILE"
    
    # 检查 AdaptiveVoxelManager 是否启用
    if grep -q "enable_adaptive_voxel.*true" "$CONFIG_FILE"; then
        echo -e "  ${YELLOW}!${NC} AdaptiveVoxelManager 已启用"
        
        # 提取关键参数
        echo -e "\n${BLUE}🔧 当前体素参数:${NC}"
        grep -E "(base_voxel_size|min_voxel_size|max_voxel_size|complexity_threshold)" "$CONFIG_FILE" | sed 's/^/  /'
        
        echo -e "\n${BLUE}🎯 当前密化参数:${NC}"
        grep -E "(densify_grad_threshold|densify_size_threshold|voxel_update_interval)" "$CONFIG_FILE" | sed 's/^/  /'
        
    elif grep -q "enable_adaptive_voxel.*false" "$CONFIG_FILE"; then
        echo -e "  ${GREEN}✓${NC} AdaptiveVoxelManager 已禁用"
    else
        echo -e "  ${RED}✗${NC} 未找到 enable_adaptive_voxel 配置"
    fi
else
    echo -e "  ${RED}✗${NC} 未找到配置文件: $CONFIG_FILE"
fi

echo

# 分析性能结果
echo -e "${BLUE}📊 性能指标分析...${NC}"

# 假设的基准值（需要根据实际情况调整）
BASELINE_PSNR=35.0
BASELINE_SSIM=0.85
BASELINE_LPIPS=0.15

echo "  当前结果 vs 预期基准:"
echo "  PSNR: 30.95 (预期: >$BASELINE_PSNR) - $(echo "30.95 < $BASELINE_PSNR" | bc -l >/dev/null 2>&1 && echo -e "${RED}偏低${NC}" || echo -e "${GREEN}正常${NC}")"
echo "  SSIM: 0.840 (预期: >$BASELINE_SSIM) - $(echo "0.840 < $BASELINE_SSIM" | bc -l >/dev/null 2>&1 && echo -e "${YELLOW}中等${NC}" || echo -e "${GREEN}良好${NC}")"
echo "  LPIPS: 0.175 (预期: <$BASELINE_LPIPS) - $(echo "0.175 > $BASELINE_LPIPS" | bc -l >/dev/null 2>&1 && echo -e "${RED}偏高${NC}" || echo -e "${GREEN}良好${NC}")"

echo

# 提供建议
echo -e "${YELLOW}💡 优化建议:${NC}"

if grep -q "enable_adaptive_voxel.*true" "$CONFIG_FILE" 2>/dev/null; then
    echo "  1. 首先进行对比测试："
    echo "     - 临时禁用 AdaptiveVoxelManager (enable_adaptive_voxel: false)"
    echo "     - 运行相同数据集并比较结果"
    echo "     - 如果性能显著提升，则需要调整体素参数"
    echo
    echo "  2. 如果确认是体素管理器导致的问题，尝试以下参数："
    echo "     - 减小 base_voxel_size: 0.1 → 0.05"
    echo "     - 减小 min_voxel_size: 0.01 → 0.005"
    echo "     - 降低 complexity_threshold: 0.5 → 0.3"
    echo "     - 降低 densify_grad_threshold: 0.0002 → 0.0001"
    echo
    echo "  3. 增加体素更新频率："
    echo "     - 减小 voxel_update_interval: 10 → 5"
else
    echo "  1. AdaptiveVoxelManager 已禁用，性能问题可能来自其他因素"
    echo "  2. 检查基础的 Gaussian-LIC 参数设置"
    echo "  3. 确认数据集质量和相机标定精度"
fi

echo

# 创建优化配置建议
echo -e "${BLUE}📝 生成优化配置建议...${NC}"

cat > "optimized_config_suggestion.yaml" << EOF
# AdaptiveVoxelManager 优化配置建议
# 基于当前性能分析生成

adaptive_voxel:
  enable_adaptive_voxel: true
  
  # 体素尺寸参数 - 更精细的分辨率
  base_voxel_size: 0.05      # 从 0.1 减小到 0.05
  min_voxel_size: 0.005      # 从 0.01 减小到 0.005
  max_voxel_size: 0.2        # 从 0.5 减小到 0.2
  
  # 复杂度计算参数 - 更敏感的检测
  complexity_threshold: 0.3   # 从 0.5 降低到 0.3
  gradient_weight: 0.4        # 增加梯度权重
  curvature_weight: 0.3       # 增加曲率权重
  density_weight: 0.3         # 增加密度权重
  
  # 更新频率 - 更频繁的更新
  update_interval: 5          # 从 10 减少到 5

coarse_to_fine:
  # 密化参数 - 更积极的密化策略
  densify_grad_threshold: 0.0001   # 从 0.0002 降低到 0.0001
  densify_size_threshold: 15.0     # 从 20.0 降低到 15.0
  voxel_update_interval: 5         # 更频繁的体素更新

# 对比测试配置
# enable_adaptive_voxel: false  # 取消注释以禁用体素管理器进行对比测试
EOF

echo -e "  ${GREEN}✓${NC} 优化配置建议已保存到: optimized_config_suggestion.yaml"

echo

# 提供测试步骤
echo -e "${YELLOW}🚀 建议的测试步骤:${NC}"
echo "  1. 备份当前配置:"
echo "     cp config/fastlivo.yaml config/fastlivo_backup.yaml"
echo
echo "  2. 对比测试 (禁用体素管理器):"
echo "     sed -i 's/enable_adaptive_voxel: true/enable_adaptive_voxel: false/' config/fastlivo.yaml"
echo "     # 运行测试并记录结果"
echo
echo "  3. 如果对比测试显示体素管理器确实影响性能，应用优化配置:"
echo "     cp optimized_config_suggestion.yaml config/fastlivo.yaml"
echo "     # 运行测试并比较结果"
echo
echo "  4. 根据结果进一步微调参数"

echo

echo -e "${GREEN}✅ 诊断完成${NC}"
echo "请按照建议的步骤进行测试和优化。"