# 三维交接接口

推荐把输入保存在仓库外，并将输出目录指向一个新的临时或工作目录。

- `physical`：要求标量 `target_frequency_MHz` 与 `beta`。其他属性不会进入导出。
- `half`：需要 `A`、`C`、`period_mm`、`connector_mm`、`auto_connector`、`radius_constraint`。可显式设置 `boundary_mode`、`left_wall`、`right_wall`。细节和示例输入见 `examples/demo_export.m`。
- `cst_half_config.json`：保留 MATLAB 侧的 `config`、`half`、`geometry` 结构；轮廓坐标各列依次为轴向 z、径向 r，单位 mm。输入附带的额外元数据不写出。
- `cst_cases.json`：只在 `paired` 边界模式下生成，列出项目接口约定的成对工况。自定义边界从配置中读取，不用该清单。
- `mesh_converged`、`mode_verified`、`stopband_verified` 初值均为 `false`；导出不代表任何求解或验收完成。

这里保留的是数据交接契约，不包含 CST 调用或自动建模。导出的 JSON 携带调用方提供的几何，因此不要公开使用私有输入生成的 JSON。试用或演示请使用合成样例。
