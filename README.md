# MATLAB 电磁轮廓与 CST 数据交接

第一版代码审阅稿。包含从原 MATLAB 工程提取的二维轮廓运算，以及一个独立的 JSON 导出接口。输入要由调用方显式传入，不读取原工程目录，不启动 Superfish 或 CST。

## 快速验证

在 MATLAB 中切换到此仓库，运行：

```matlab
addpath('src', 'examples');
folder = demo_export();
disp(folder)
r = runtests('tests');
assert(all([r.Passed]))
```

示例使用人为构造的尺寸和频率占位值，只验证轮廓及文件格式，不代表可用的设备设计，也不是求解验证。

## 导出接口

`sf_export_cst_half(outputDir, physical, half)` 只接受新的输出目录。输出 `cst_half_config.json`；选择成对边界时还会输出 `cst_cases.json`。详见 [接口说明](docs/export-interface.md)。

首版不含原来的 MATLAB 界面、Superfish 求解驱动、Python/CST 自动建模或第三方软件。也不含研究记录、真实项目参数、原始模型、运行配置、生成结果或聊天记录。

## 发布状态

供作者私下审阅，尚未设定开源许可证。公开发布前请确认可授权的范围并选择许可证，不要把自用输入、生成的导出包或第三方安装文件提交到仓库。
