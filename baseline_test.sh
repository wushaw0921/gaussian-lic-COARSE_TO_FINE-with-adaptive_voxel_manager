#!/bin/bash

# 基准测试脚本 - 验证AdaptiveVoxelManager的实际影响

echo "🧪 基准测试 - 验证AdaptiveVoxelManager影响"
echo "=============================================="

# 设置颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_FILE="config/fastlivo.yaml"
BACKUP_FILE="config/fastlivo_baseline_backup.yaml"
RESULTS_FILE="baseline_test_results.txt"

# 检查配置文件
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ 错误: 未找到配置文件 $CONFIG_FILE${NC}"
    exit 1
fi

echo -e "${BLUE}📋 准备基准测试...${NC}"

# 1. 备份当前配置
echo "  1. 备份当前配置..."
cp "$CONFIG_FILE" "$BACKUP_FILE"
echo -e "     ${GREEN}✓${NC} 配置已备份到: $BACKUP_FILE"

# 2. 创建基准测试配置
echo "  2. 创建基准测试配置..."

# 禁用AdaptiveVoxelManager
sed -i 's/enable_adaptive_voxel: true/enable_adaptive_voxel: false/' "$CONFIG_FILE"

# 同时优化基础参数以获得更好的基准
cat >> temp_baseline_config.yaml << 'EOF'

# 基准测试优化参数
coarse_to_fine:
  # 更积极的密化策略
  densify_grad_threshold: 0.00008    # 更低的梯度阈值
  densify_size_threshold: 12.0       # 更小的尺寸阈值
  prune_opacity_threshold: 0.005     # 更保守的修剪
  prune_scale_threshold: 50.0        # 更保守的尺寸修剪
  
  # 更频繁的优化
  densify_interval: 100              # 更频繁的密化
  prune_interval: 100                # 更频繁的修剪
  
  # 学习率调整
  position_lr_init: 0.00016          # 稍高的位置学习率
  position_lr_final: 0.0000016       # 
  position_lr_delay_mult: 0.01       # 
  position_lr_max_steps: 30000       # 
  
  feature_lr: 0.0025                 # 特征学习率
  opacity_lr: 0.05                   # 透明度学习率
  scaling_lr: 0.005                  # 缩放学习率
  rotation_lr: 0.001                 # 旋转学习率
EOF

# 合并配置
python3 -c "
import yaml

# 读取当前配置
with open('$CONFIG_FILE', 'r') as f:
    config = yaml.safe_load(f)

# 读取基准优化配置
with open('temp_baseline_config.yaml', 'r') as f:
    baseline_config = yaml.safe_load(f)

# 合并配置
if 'coarse_to_fine' in baseline_config:
    if 'coarse_to_fine' not in config:
        config['coarse_to_fine'] = {}
    config['coarse_to_fine'].update(baseline_config['coarse_to_fine'])

# 写回配置
with open('$CONFIG_FILE', 'w') as f:
    yaml.dump(config, f, default_flow_style=False, indent=2)
" 2>/dev/null || echo "Python配置合并失败，使用手动配置"

# 清理临时文件
rm -f temp_baseline_config.yaml

echo -e "     ${GREEN}✓${NC} 基准测试配置已应用"

# 3. 显示配置变化
echo -e "\n${BLUE}🔧 配置变化:${NC}"
echo "  - AdaptiveVoxelManager: 已禁用"
echo "  - 密化梯度阈值: 降低到 0.00008"
echo "  - 密化尺寸阈值: 降低到 12.0"
echo "  - 修剪策略: 更保守"
echo "  - 学习率: 优化调整"

# 4. 创建测试记录模板
echo -e "\n${BLUE}📊 创建测试记录模板...${NC}"

cat > "$RESULTS_FILE" << 'EOF'
# 基准测试结果记录
# ==================

## 测试配置
- AdaptiveVoxelManager: 禁用
- 密化策略: 激进 (grad_threshold=0.00008, size_threshold=12.0)
- 修剪策略: 保守 (opacity_threshold=0.005, scale_threshold=50.0)
- 学习率: 优化调整

## 测试结果 (请填写实际运行结果)
```
[Number of Final Gaussians] _______
[Training View PSNR] _______
[Training View SSIM] _______
[Training View LPIPS] _______
[In-Sequence Novel View PSNR] _______
[In-Sequence Novel View SSIM] _______
[In-Sequence Novel View LPIPS] _______
[Total Mapping Time] _______s
```

## 与优化后AdaptiveVoxelManager对比
| 指标 | 基准测试 | AdaptiveVoxelManager优化 | 差异 | 结论 |
|------|----------|-------------------------|------|------|
| PSNR (训练) | _____ | 30.98 | _____ | _____ |
| SSIM (训练) | _____ | 0.841 | _____ | _____ |
| LPIPS (训练) | _____ | 0.175 | _____ | _____ |
| 高斯点数 | _____ | 371699 | _____ | _____ |
| 时间 | _____ | 58.78s | _____ | _____ |

## 分析结论
- [ ] 基准测试显著更好 (PSNR提升>1dB) → AdaptiveVoxelManager有根本问题
- [ ] 基准测试略有改善 (PSNR提升0.5-1dB) → 参数需要大幅调整
- [ ] 基准测试相似 (PSNR差异<0.5dB) → 问题可能在其他地方
- [ ] 基准测试更差 → AdaptiveVoxelManager确实有帮助，需要进一步优化

## 下一步行动
基于测试结果选择:
1. 如果基准测试显著更好 → 重新设计AdaptiveVoxelManager
2. 如果基准测试略有改善 → 激进参数调整
3. 如果基准测试相似 → 检查数据集和其他因素
4. 如果基准测试更差 → 继续优化AdaptiveVoxelManager参数
EOF

echo -e "     ${GREEN}✓${NC} 测试记录模板已创建: $RESULTS_FILE"

# 5. 提供运行指导
echo -e "\n${YELLOW}🚀 运行指导:${NC}"
echo "  1. 现在运行相同的数据集测试"
echo "  2. 记录所有性能指标到 $RESULTS_FILE"
echo "  3. 与之前的结果进行对比分析"
echo "  4. 根据结果决定下一步策略"

echo -e "\n${YELLOW}⚠️  重要提醒:${NC}"
echo "  - 确保使用相同的数据集和参数"
echo "  - 记录完整的运行日志"
echo "  - 测试完成后可以恢复原配置: cp $BACKUP_FILE $CONFIG_FILE"

echo -e "\n${BLUE}📈 预期结果分析:${NC}"
echo "  如果基准测试 PSNR > 32.0:"
echo "    → AdaptiveVoxelManager确实影响性能，需要重新设计"
echo "  如果基准测试 PSNR 30.5-32.0:"
echo "    → 轻微改善，需要激进参数调整"
echo "  如果基准测试 PSNR < 30.5:"
echo "    → 问题可能不在AdaptiveVoxelManager"

echo -e "\n${GREEN}✅ 基准测试配置完成${NC}"
echo "请运行测试并记录结果到 $RESULTS_FILE"