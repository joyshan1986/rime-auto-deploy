# 其他 Windows 电脑部署指南

> 适用于 NUC、LG 笔记本等其他 Windows 机器。
> 仓库地址: https://github.com/joyshan1986/rime-auto-deploy

---

## 步骤总览

```
[1] 装 Git           ← 一次性
[2] 装小狼毫 Weasel    ← 一次性
[3] clone 仓库        ← 一次性
[4] 双击 install.bat  ← 部署 / 以后同步配置时也用这个
[5] Windows 系统设置   ← 一次性
[6] 测试输入
```

---

## [1] 安装 Git for Windows

下载: <https://git-scm.com/downloads>

安装一路默认即可,**确保勾选"添加到 PATH"**。

验证(打开 PowerShell 或 cmd):
```powershell
git --version
```
能看到版本号(如 `git version 2.53.x`)就 OK。

---

## [2] 安装小狼毫 Weasel

下载: <https://rime.im/download/>

⚠️ **务必使用默认安装路径**(`C:\Program Files\Rime\weasel-x.x.x\`),否则 `install.ps1` 找不到 `WeaselDeployer.exe`,需要手动部署。

安装后**先不要做任何配置**,等下面脚本一键搞定。

---

## [3] Clone 仓库

打开 PowerShell,选一个你喜欢的目录(下面以 `D:\Portable Apps` 为例):

```powershell
cd "D:\Portable Apps"
git clone https://github.com/joyshan1986/rime-auto-deploy.git
cd rime-auto-deploy
```

如果遇到 GitHub 网络问题(GFW),先设代理:
```powershell
$env:HTTPS_PROXY = "http://127.0.0.1:7890"   # 替换 7890 为你梯子的端口
git clone https://github.com/joyshan1986/rime-auto-deploy.git
```

---

## [4] 一键部署

**双击 `install.bat`** 即可。

或在 PowerShell 里执行:
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会自动:
1. 结束所有 Weasel 进程
2. **删除** `%APPDATA%\Rime`(包括旧的用户词库)
3. Clone 最新雾凇拼音
4. 复制 `custom/*.yaml`(默认英文输入 + 无模糊音 + 标点跟随模式)
5. 触发 `WeaselDeployer.exe /deploy`

⚠️ 第 2 步会**清掉旧的用户词库** —— 如果以前在这台电脑用过 Rime 且词库有价值,先手动备份 `%APPDATA%\Rime` 再跑。

---

## [5] Windows 系统设置(让所有窗口共用同一个输入状态)

**设置 → 时间和语言 → 输入 → 高级键盘设置** → 取消勾选:

> ☐ 让我为每个应用窗口使用不同的输入法

不取消的话,每个程序窗口会单独记忆中/英文状态,切来切去很混乱。

---

## [6] 测试输入

任意打开一个窗口(浏览器、记事本都行),开始打字:

| 操作 | 预期结果 |
|---|---|
| 直接打字 | **英文**(默认是英文模式) |
| 按 `Shift` | 切到中文模式,可以打拼音 |
| 中文模式下按 `,` | 输出中文逗号 `,` |
| 再按 `Shift` | 回到英文模式 |
| 打 `nihao` | 候选词应该有"你好",且**不会被 lihao / nihau 等模糊音污染** |

如果以上都符合,完工。

---

## 以后怎么同步配置(任何机器改了 custom 后)

**改的那台电脑(push):**
```powershell
cd "D:\Portable Apps\rime-auto-deploy"
git add custom/
git commit -m "tweak: 改了某某配置"
git push
```

**其他电脑(pull + 重新部署):**
```powershell
cd "D:\Portable Apps\rime-auto-deploy"
git pull
.\install.bat   # 或双击
```

---

## 故障排查

### `git clone` 报 fatal / 网络超时
GFW 拦截。设代理后重试(见步骤 3)。

### `install.ps1` 报 "无法加载, 因为在此系统上禁止运行脚本"
PowerShell 执行策略被锁。两个办法:
- **A**(临时) 改用 `install.bat` 双击,内部已加 `-ExecutionPolicy Bypass`
- **B**(一劳永逸) 以管理员开 PowerShell 跑一次:
  ```powershell
  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
  ```

### 脚本最后一步说"未找到 WeaselDeployer.exe"
小狼毫装在了非默认路径。手动操作:
- 右键托盘小狼毫图标 → "重新部署"

### 部署后输入法没反应 / 托盘没图标
- 重启系统后再试一次
- 或手动启动 `C:\Program Files\Rime\weasel-x.x.x\WeaselServer.exe`

### 默认还是中文模式,不是英文
检查 `%APPDATA%\Rime\rime_ice.custom.yaml` 是否包含:
```yaml
patch:
  switches/@0/reset: 1
  switches/@1/reset: 0
```
有的话,右键托盘 → 重新部署一次。还不行的话,改 `%APPDATA%\Rime\build\rime_ice.schema.yaml`(参考仓库里的 `雾凇拼音-默认英文输入配置说明.md`)。

---

## 路径速查

| 名称 | 路径 |
|---|---|
| Rime 配置目录 | `%APPDATA%\Rime`(= `C:\Users\<用户名>\AppData\Roaming\Rime`) |
| 小狼毫程序 | `C:\Program Files\Rime\weasel-x.x.x\` |
| 本仓库建议位置 | `D:\Portable Apps\rime-auto-deploy`(任意位置都行) |
