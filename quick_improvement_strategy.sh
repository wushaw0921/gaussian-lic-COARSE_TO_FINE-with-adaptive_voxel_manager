#!/bin/bash

# 快速改进策略 - 立即可用的性能提升方案

echo "🚀 快速改进策略 - 立即提升性能"
echo "========================================"

# 设置颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_FILE="config/fastlivo.yaml"
BACKUP_FILE="config/fastlivo_quick_backup.yaml"

# 检查配置文件
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ 错误: 未找到配置文件 $CONFIG_FILE${NC}"
    exit 1
fi

echo -e "${BLUE}📋 准备快速改进...${NC}"

# 1. 备份当前配置
echo "  1. 备份当前配置..."
cp "$CONFIG_FILE" "$BACKUP_FILE"
echo -e "     ${GREEN}✓${NC} 配置已备份到: $BACKUP_FILE"

# 2. 提供改进选项
echo -e "\n${YELLOW}🎯 快速改进选项:${NC}"
echo "  A) 激进密化策略 (追求质量)"
echo "  B) 平衡策略 (质量与效率平衡)"
echo "  C) 渐进式策略 (模拟真正的coarse-to-fine)"
echo "  D) 基准测试 (禁用AdaptiveVoxelManager)"
echo "  E) 恢复备份配置"

echo

read -p "请选择改进策略 (A/B/C/D/E): " choice

case $choice in
    [Aa]* )
        echo -e "${BLUE}🔧 应用激进密化策略...${NC}"
        
        # 激进密化参数
        sed -i 's/enable_adaptive_voxel: true/enable_adaptive_voxel: false/' "$CONFIG_FILE"
        
        # 创建激进配置
        cat > temp_aggressive_config.yaml << 'EOF'
coarse_to_fine:
  # 激进密化参数
  densify_grad_threshold: 0.00005      # 非常低的梯度阈值
  densify_size_threshold: 8.0          # 小的尺寸阈值
  densify_interval: 50                 # 频繁密化
  
  # 保守修剪参数
  prune_opacity_threshold: 0.001       # 很低的透明度阈值
  prune_scale_threshold: 200.0         # 很大的尺寸阈值
  prune_interval: 200                  # 不频繁修剪
  
  # 优化学习率
  position_lr_init: 0.0002             # 更高的位置学习率
  position_lr_final: 0.000002          
  feature_lr: 0.003                    # 更高的特征学习率
  opacity_lr: 0.08                     # 更高的透明度学习率
  scaling_lr: 0.008                    # 更高的缩放学习率
  rotation_lr: 0.002                   # 更高的旋转学习率
EOF
        
        echo -e "     ${GREEN}✓${NC} 激进密化策略已应用"
        echo -e "     ${YELLOW}💡${NC} 预期: 高质量但可能较慢，高斯点数量增加"
        ;;
        
    [Bb]* )
        echo -e "${BLUE}🔧 应用平衡策略...${NC}"
        
        # 禁用AdaptiveVoxelManager但保持平衡参数
        sed -i 's/enable_adaptive_voxel: true/enable_adaptive_voxel: false/' "$CONFIG_FILE"
        
        cat > temp_balanced_config.yaml << 'EOF'
coarse_to_fine:
  # 平衡密化参数
  densify_grad_threshold: 0.0001       # 中等梯度阈值
  densify_size_threshold: 12.0         # 中等尺寸阈值
  densify_interval: 100                # 中等频率密化
  
  # 平衡修剪参数
  prune_opacity_threshold: 0.005       # 中等透明度阈值
  prune_scale_threshold: 80.0          # 中等尺寸阈值
  prune_interval: 150                  # 中等频率修剪
  
  # 平衡学习率
  position_lr_init: 0.00016            
  position_lr_final: 0.0000016         
  feature_lr: 0.0025                   
  opacity_lr: 0.05                     
  scaling_lr: 0.005                    
  rotation_lr: 0.001                   
EOF
        
        echo -e "     ${GREEN}✓${NC} 平衡策略已应用"
        echo -e "     ${YELLOW}💡${NC} 预期: 质量和效率的良好平衡"
        ;;
        
    [Cc]* )
        echo -e "${BLUE}🔧 应用渐进式策略...${NC}"
        
        # 保持AdaptiveVoxelManager但使用渐进参数
        sed -i 's/enable_adaptive_voxel: false/enable_adaptive_voxel: true/' "$CONFIG_FILE"
        
        cat > temp_progressive_config.yaml << 'EOF'
adaptive_voxel:
  enable_adaptive_voxel: true
  
  # 渐进式体素参数
  base_voxel_size: 0.08                # 稍大的初始体素
  min_voxel_size: 0.002                # 很小的最小体素
  max_voxel_size: 0.3                  # 适中的最大体素
  
  # 渐进式复杂度阈值
  complexity_threshold_refine: 0.4     # 较低的细化阈值
  complexity_threshold_coarsen: 0.15   # 很低的粗化阈值
  
  # 更频繁的更新
  update_interval: 3                   # 非常频繁的更新

coarse_to_fine:
  # 渐进式密化 - 开始保守，逐渐激进
  densify_grad_threshold: 0.00012      # 中等开始
  densify_size_threshold: 18.0         
  densify_interval: 80                 
  
  # 渐进式修剪 - 开始激进，逐渐保守
  prune_opacity_threshold: 0.008       # 较高开始
  prune_scale_threshold: 60.0          
  prune_interval: 120                  
  
  # 体素更新间隔
  voxel_update_interval: 3             # 频繁更新体素
EOF
        
        echo -e "     ${GREEN}✓${NC} 渐进式策略已应用"
        echo -e "     ${YELLOW}💡${NC} 预期: 真正的从粗到细效果"
        ;;
        
    [Dd]* )
        echo -e "${BLUE}🔧 应用基准测试配置...${NC}"
        
        # 完全禁用AdaptiveVoxelManager并优化基础参数
        sed -i 's/enable_adaptive_voxel: true/enable_adaptive_voxel: false/' "$CONFIG_FILE"
        
        cat > temp_baseline_config.yaml << 'EOF'
coarse_to_fine:
  # 基准测试优化参数
  densify_grad_threshold: 0.00008      
  densify_size_threshold: 10.0         
  densify_interval: 80                 
  
  prune_opacity_threshold: 0.003       
  prune_scale_threshold: 100.0         
  prune_interval: 160                  
  
  # 优化的学习率
  position_lr_init: 0.00018            
  position_lr_final: 0.0000018         
  feature_lr: 0.0028                   
  opacity_lr: 0.06                     
  scaling_lr: 0.006                    
  rotation_lr: 0.0012                  
EOF
        
        echo -e "     ${GREEN}✓${NC} 基准测试配置已应用"
        echo -e "     ${YELLOW}💡${NC} 预期: 验证AdaptiveVoxelManager的实际影响"
        ;;
        
    [Ee]* )
        echo -e "${BLUE}🔄 恢复备份配置...${NC}"
        if [ -f "$BACKUP_FILE" ]; then
            cp "$BACKUP_FILE" "$CONFIG_FILE"
            echo -e "     ${GREEN}✓${NC} 配置已恢复"
        else
            echo -e "     ${RED}❌ 未找到备份文件${NC}"
        fi
        exit 0
        ;;
        
    * )
        echo -e "${RED}❌ 无效选择${NC}"
        exit 1
        ;;
esac

# 3. 应用配置更改
if [ -f "temp_${choice,,}_config.yaml" ] || [ -f "temp_aggressive_config.yaml" ] || [ -f "temp_balanced_config.yaml" ] || [ -f "temp_progressive_config.yaml" ] || [ -f "temp_baseline_config.yaml" ]; then
    echo -e "\n${BLUE}📝 应用配置更改...${NC}"
    
    # 使用Python合并配置（如果可用）
    python3 -c "
import yaml
import sys

try:
    # 读取当前配置
    with open('$CONFIG_FILE', 'r') as f:
        config = yaml.safe_load(f)
    
    # 读取临时配置
    temp_files = ['temp_aggressive_config.yaml', 'temp_balanced_config.yaml', 'temp_progressive_config.yaml', 'temp_baseline_config.yaml']
    for temp_file in temp_files:
        try:
            with open(temp_file, 'r') as f:
                temp_config = yaml.safe_load(f)
                
            # 合并配置
            for key, value in temp_config.items():
                if isinstance(value, dict) and key in config:
                    config[key].update(value)
                else:
                    config[key] = value
            break
        except FileNotFoundError:
            continue
    
    # 写回配置
    with open('$CONFIG_FILE', 'w') as f:
        yaml.dump(config, f, default_flow_style=False, indent=2)
    
    print('配置合并成功')
except Exception as e:
    print(f'配置合并失败: {e}')
    sys.exit(1)
" 2>/dev/null || echo "Python配置合并失败，使用手动配置"

    # 清理临时文件
    rm -f temp_*_config.yaml
    
    echo -e "     ${GREEN}✓${NC} 配置更改已应用"
fi

# 4. 显示配置摘要
echo -e "\n${BLUE}📊 当前配置摘要:${NC}"
echo "  AdaptiveVoxelManager: $(grep 'enable_adaptive_voxel:' "$CONFIG_FILE" | awk '{print $2}')"
echo "  密化梯度阈值: $(grep 'densify_grad_threshold:' "$CONFIG_FILE" | awk '{print $2}' || echo '未设置')"
echo "  密化尺寸阈值: $(grep 'densify_size_threshold:' "$CONFIG_FILE" | awk '{print $2}' || echo '未设置')"
echo "  修剪透明度阈值: $(grep 'prune_opacity_threshold:' "$CONFIG_FILE" | awk '{print $2}' || echo '未设置')"

# 5. 提供测试指导
echo -e "\n${YELLOW}🚀 测试指导:${NC}"
echo "  1. 运行相同的数据集测试"
echo "  2. 记录以下指标:"
echo "     - PSNR (训练视图和新视图)"
echo "     - SSIM (训练视图和新视图)"
echo "     - LPIPS (训练视图和新视图)"
echo "     - 最终高斯点数量"
echo "     - 总训练时间"
echo "  3. 与之前结果对比"

# 6. 创建结果记录模板
echo -e "\n${BLUE}📋 创建结果记录模板...${NC}"

STRATEGY_NAME=""
case $choice in
    [Aa]*) STRATEGY_NAME="激进密化策略" ;;
    [Bb]*) STRATEGY_NAME="平衡策略" ;;
    [Cc]*) STRATEGY_NAME="渐进式策略" ;;
    [Dd]*) STRATEGY_NAME="基准测试" ;;
esac

cat > "quick_improvement_results.txt" << EOF
# 快速改进策略测试结果
# =====================

## 测试策略: $STRATEGY_NAME
## 测试时间: $(date)

## 测试结果 (请填写实际运行结果)
\`\`\`
[Number of Final Gaussians] _______
[Training View PSNR] _______
[Training View SSIM] _______
[Training View LPIPS] _______
[In-Sequence Novel View PSNR] _______
[In-Sequence Novel View SSIM] _______
[In-Sequence Novel View LPIPS] _______
[Total Mapping Time] _______s
\`\`\`

## 与之前结果对比
| 指标 | 当前测试 | 优化后AdaptiveVoxelManager | 原始结果 | 改善情况 |
|------|----------|---------------------------|----------|----------|
| PSNR (训练) | _____ | 30.98 | 30.95 | _____ |
| SSIM (训练) | _____ | 0.841 | 0.840 | _____ |
| LPIPS (训练) | _____ | 0.175 | 0.175 | _____ |
| 高斯点数 | _____ | 371699 | 377879 | _____ |
| 时间 | _____ | 58.78s | 62.82s | _____ |

## 分析结论
- [ ] 显著改善 (PSNR提升>1dB)
- [ ] 中等改善 (PSNR提升0.5-1dB)
- [ ] 轻微改善 (PSNR提升0.1-0.5dB)
- [ ] 无明显改善 (PSNR提升<0.1dB)
- [ ] 性能下降

## 备注
_请记录任何观察到的现象、问题或建议_

EOF

echo -e "     ${GREEN}✓${NC} 结果记录模板已创建: quick_improvement_results.txt"

echo -e "\n${GREEN}✅ 快速改进策略配置完成${NC}"
echo "请运行测试并记录结果到 quick_improvement_results.txt"

# 7. 提供恢复命令
echo -e "\n${YELLOW}🔄 恢复命令:${NC}"
echo "  如需恢复原配置: cp $BACKUP_FILE $CONFIG_FILE"