#!/bin/bash

# 快速对比测试脚本 - 测试 AdaptiveVoxelManager 的影响

echo "🧪 AdaptiveVoxelManager 对比测试"
echo "================================"

# 设置颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_FILE="config/fastlivo.yaml"
BACKUP_FILE="config/fastlivo_backup.yaml"

# 检查配置文件
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ 错误: 未找到配置文件 $CONFIG_FILE${NC}"
    exit 1
fi

echo -e "${BLUE}📋 准备对比测试...${NC}"

# 1. 备份当前配置
echo "  1. 备份当前配置..."
cp "$CONFIG_FILE" "$BACKUP_FILE"
echo -e "     ${GREEN}✓${NC} 配置已备份到: $BACKUP_FILE"

# 2. 检查当前 AdaptiveVoxelManager 状态
if grep -q "enable_adaptive_voxel.*true" "$CONFIG_FILE"; then
    CURRENT_STATE="enabled"
    echo -e "     ${YELLOW}!${NC} 当前 AdaptiveVoxelManager 已启用"
else
    CURRENT_STATE="disabled"
    echo -e "     ${GREEN}✓${NC} 当前 AdaptiveVoxelManager 已禁用"
fi

echo

# 3. 提供测试选项
echo -e "${YELLOW}🎯 测试选项:${NC}"
echo "  A) 禁用 AdaptiveVoxelManager 进行基准测试"
echo "  B) 应用优化参数测试"
echo "  C) 恢复原始配置"
echo "  D) 查看当前配置差异"

echo

read -p "请选择测试选项 (A/B/C/D): " choice

case $choice in
    [Aa]* )
        echo -e "${BLUE}🔧 禁用 AdaptiveVoxelManager...${NC}"
        sed -i 's/enable_adaptive_voxel: true/enable_adaptive_voxel: false/' "$CONFIG_FILE"
        echo -e "  ${GREEN}✓${NC} AdaptiveVoxelManager 已禁用"
        echo -e "  ${YELLOW}💡${NC} 现在可以运行测试并记录基准性能"
        echo
        echo -e "${YELLOW}📊 预期结果:${NC}"
        echo "  - 如果性能显著提升，说明当前体素参数需要优化"
        echo "  - 如果性能相似，说明问题可能在其他地方"
        ;;
    [Bb]* )
        echo -e "${BLUE}🔧 应用优化参数...${NC}"
        if [ -f "optimized_config_suggestion.yaml" ]; then
            # 合并优化参数到现有配置
            echo "  正在应用优化参数..."
            
            # 创建临时优化配置
            cat > temp_optimized.yaml << 'EOF'
# 临时优化配置 - 只修改关键参数
adaptive_voxel:
  enable_adaptive_voxel: true
  base_voxel_size: 0.05
  min_voxel_size: 0.005
  max_voxel_size: 0.2
  complexity_threshold_refine: 0.5
  complexity_threshold_coarsen: 0.2
  gradient_weight: 0.4
  curvature_weight: 0.3
  density_weight: 0.3

coarse_to_fine:
  densify_grad_threshold: 0.0001
  densify_size_threshold: 15.0
  voxel_update_interval: 5
EOF
            
            # 更新配置文件中的关键参数
            sed -i 's/base_voxel_size: 0.1/base_voxel_size: 0.05/' "$CONFIG_FILE"
            sed -i 's/densify_grad_threshold: 0.00015/densify_grad_threshold: 0.0001/' "$CONFIG_FILE"
            sed -i 's/densify_size_threshold: 25.0/densify_size_threshold: 15.0/' "$CONFIG_FILE"
            sed -i 's/voxel_update_interval: 10/voxel_update_interval: 5/' "$CONFIG_FILE"
            sed -i 's/complexity_threshold_coarsen: 0.3/complexity_threshold_coarsen: 0.2/' "$CONFIG_FILE"
            
            rm temp_optimized.yaml
            
            echo -e "  ${GREEN}✓${NC} 优化参数已应用"
            echo -e "  ${YELLOW}💡${NC} 现在可以运行测试并比较性能"
        else
            echo -e "  ${RED}❌ 未找到优化配置文件${NC}"
        fi
        ;;
    [Cc]* )
        echo -e "${BLUE}🔄 恢复原始配置...${NC}"
        if [ -f "$BACKUP_FILE" ]; then
            cp "$BACKUP_FILE" "$CONFIG_FILE"
            echo -e "  ${GREEN}✓${NC} 配置已恢复"
        else
            echo -e "  ${RED}❌ 未找到备份文件${NC}"
        fi
        ;;
    [Dd]* )
        echo -e "${BLUE}📋 配置差异:${NC}"
        if [ -f "$BACKUP_FILE" ]; then
            echo "  原始配置 vs 当前配置:"
            diff "$BACKUP_FILE" "$CONFIG_FILE" || echo "  配置文件相同"
        else
            echo -e "  ${RED}❌ 未找到备份文件进行比较${NC}"
        fi
        ;;
    * )
        echo -e "${RED}❌ 无效选择${NC}"
        exit 1
        ;;
esac

echo

# 4. 提供运行建议
echo -e "${YELLOW}🚀 下一步建议:${NC}"
echo "  1. 运行相同的数据集测试"
echo "  2. 记录以下指标:"
echo "     - PSNR (训练视图和新视图)"
echo "     - SSIM (训练视图和新视图)" 
echo "     - LPIPS (训练视图和新视图)"
echo "     - 最终高斯点数量"
echo "     - 总训练时间"
echo "  3. 比较结果并选择最佳配置"

echo

echo -e "${BLUE}📊 性能比较表格模板:${NC}"
cat << 'EOF'
| 配置                    | PSNR (训练) | PSNR (新视图) | SSIM (训练) | SSIM (新视图) | LPIPS (训练) | LPIPS (新视图) | 高斯点数 | 时间 |
|------------------------|-------------|---------------|-------------|---------------|--------------|----------------|----------|------|
| 原始 (体素启用)         | 30.95       | 30.66         | 0.840       | 0.832         | 0.175        | 0.177          | 377879   | 62.82s |
| 基准 (体素禁用)         | ?           | ?             | ?           | ?             | ?            | ?              | ?        | ?    |
| 优化 (体素优化参数)     | ?           | ?             | ?           | ?             | ?            | ?              | ?        | ?    |
EOF

echo

echo -e "${GREEN}✅ 对比测试准备完成${NC}"
echo "请运行测试并填写上述表格以进行性能比较。"