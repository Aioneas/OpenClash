# Aioneas / OpenClash

公开版 OpenClash 配置仓库，用于把 **Surge / Sugar 的分流逻辑** 迁移到 **OpenClash**，同时保持你的 **订阅链接不变**。

## 设计目标

本仓库解决的是这类需求：

- 节点仍然由你原来的 Clash 订阅提供；
- OpenClash 继续使用原订阅链接自动更新；
- 但最终运行时的 **代理组 / 规则 / rule-providers**，按你的 Surge / Sugar 逻辑重建。
- 若 OpenClash 为 Fake-IP 过滤注入 `oc-cn-domain` 规则集，覆写时会保留它，避免 DNS 引用失效；未注入时不会额外创建。

也就是说：

- **节点来源不变**
- **分流结构重建**
- **公开仓库脱敏**

---

## 仓库结构

```text
openclash/
  custom/
    openclash_custom_overwrite.sh      # OpenClash 调用入口
    aioneas_openclash_overwrite.rb     # 实际覆写逻辑
    openclash_custom_rules.list        # 主规则顺序
    openclash_custom_rules_2.list      # 预留扩展规则
scripts/
  validate_repo.sh                     # 本地校验仓库文件
  sync_to_router.sh                    # 一键同步到路由器
public/
  openclash.public.reference.yaml      # 脱敏参考配置
  f50-policy-icons.reference.yaml      # F50 策略组图标映射（不含私人配置）
README.md
```

> 说明：规则内容主源已统一迁移到 `Aioneas/Surge/List/*.list` 与 `*.clash.yaml`，OpenClash 仓库只维护覆写逻辑、策略组与规则顺序。

---

## 大陆直连和 DNS

应用规则和局域网规则优先。接下来按 DustinWin 的 `cn.mrs` 域名库、`cnip.mrs` 地址库和本地 GeoIP 判断大陆直连，其余交给 `Final`。地址规则使用 `no-resolve`，不会为了匹配 IP 额外查询 DNS。覆写脚本保留设备自己的 DNS 设置。

F50 可参考[分流示例](public/f50-routing.reference.yaml)合并已有规则。直连测速使用小米，代理测速使用 Google。面板控制测速请求，配置文件里的规则只决定流量去向。

## 当前迁移范围

已迁移的核心能力：

- 代理组（proxy-groups）
- 规则集（rule-providers）
- 规则顺序（rules）
- 区域节点组自动归类：
  - `HK`
  - `JP`
  - `SG`
  - `TW`
  - `US`
  - `PH`
- 业务分组：
  - `Final`
  - `Google`
  - `Apple`
  - `Apple Intelligence`（默认 `US`）
  - `Apple News`（默认 `US`，使用 iOS 专用域名清单）
  - `X`
  - `Muse`（Meta AI 服务，优先匹配）
  - `Facebook`（登录、消息及共享 CDN）
  - `Grok`（含 Grok Bot 的共享服务地址）
  - `Antigravity`（默认 `HK`，规则先于通用 Google 分流）
  - `OpenAI`
  - `Claude`
  - `YouTube`
  - `Netflix`
  - `Disney`
  - `HBOMax`
  - `Bahamut`
  - `BiliBili`
  - `Spotify`
  - `Steam`
  - `Telegram`
  - `Microsoft`
  - `GitHub`
  - `PayPal`
  - `Link`
  - `QQ`、`拼多多`、`番茄小说`、`小红书`、`看理想`、`抖音`、`支付宝`、`米家`、`微信读书`、`中国银行`、`中国农业银行`、`掌上生活`（各自默认 `DIRECT`）
  - `Economist`
  - `NewYorkTimes`
  - `Caixin`
  - `Speedtest`
  - `BlockiOSUpdate`（默认 `REJECT`，需要更新时选 `DIRECT`）

12 个应用各有一个选择组，首选 `DIRECT`，每天更新远程规则。微信读书与 QQ 分开匹配，微信沿用 `WeChat`。米家只覆盖智能家居服务，掌上生活采用招商银行信用卡相关域名。

域名规则会跟随 DNS 变化。部分服务另有核对过 DNS 和 TLS 证书的单个 IPv4 地址，供直接连接 IP 时匹配。地址可能变动，更新前请重新核实。番茄小说使用域名匹配，避免把共享 CDN 和字节跳动的通用网关划给一个应用。

系统更新策略组位于业务组末尾、地区组之前。更新规则仍在首位，优先于通用 Apple 分流。

---

## 不在本仓库迁移范围内

以下是 Surge / Sugar 特有能力，不会直接迁移到 OpenClash：

- MITM
- URL Rewrite
- Surge Module
- Surge Script / Sugar 专有脚本逻辑

所以本仓库的定位是：

> **迁移可稳定维护的代理分流逻辑，不迁移 Surge 私有能力。**

---

## 使用方式

### 1. OpenClash 订阅链接保持原样

在 OpenClash 中继续使用你原来的 Clash 订阅地址，不需要改成这个仓库地址。

### 2. 路由器后台建议保持的状态（重要）

为了避免 OpenClash 在 Ruby 覆写前提前注入自定义规则 / 规则集，导致出现“因未找到对应的策略组或代理”的假警告，建议长期保持以下约定：

- `openclash.config.enable_custom_clash_rules='0'`
- OpenClash 后台「Other Rule Providers Append / 其他规则集追加」保持为空
- OpenClash 后台「Rule Providers / 自定义规则集追加」保持为空
- 不在 LuCI 后台零散维护 `AI Suite` 一类附加项；统一回收到仓库维护
- 订阅本身只负责提供节点，不负责维护最终分流结构

### 3. 当前唯一推荐的生效链路

1. OpenClash 拉取原始 Clash 订阅；
2. OpenClash 生成基础配置；
3. `/etc/openclash/custom/openclash_custom_overwrite.sh` 被调用；
4. `aioneas_openclash_overwrite.rb` 重建最终 `proxy-groups` / `rule-providers` / `rules`；
5. OpenClash 启动最终生成的 `clash.yaml`。

也就是说，当前方案的核心是：

> **保留原订阅拉节点，只用 Ruby 覆写重建分流。**

### 4. 将本仓库的自定义文件同步到路由器

仓库更新不会自动安装到路由器：回到家后需要同步自定义文件并重启 OpenClash，再验证规则与图标。`Grok` 包含部分 Cursor 共用服务地址，这些地址也会跟随 Grok 策略。

需要同步到：

- `/etc/openclash/custom/openclash_custom_overwrite.sh`
- `/etc/openclash/custom/aioneas_openclash_overwrite.rb`
- `/etc/openclash/custom/openclash_custom_rules.list`
- `/etc/openclash/custom/openclash_custom_rules_2.list`

### 5. 重启 OpenClash

OpenClash 在处理配置时会自动调用：

- `openclash_custom_overwrite.sh`
- 然后由它调用 `aioneas_openclash_overwrite.rb`

覆写后的最终配置会在 OpenClash 运行配置中生效。

### 6. 启动后快速验收

启动后看到以下日志，一般说明链路正常：

- `Tip: Start Running Aioneas OpenClash Custom Overwrite...`
- `Info: Aioneas OpenClash overwrite applied successfully.`
- `OpenClash Start Successful!`

如果再次出现以下症状，优先检查后台设置是否被改回：

- `因未找到对应的策略组或代理`
- `AI Suite`
- 某个 `RULE-SET` 或 `MATCH,Final` 被跳过

---

## 一键同步脚本

仓库自带：

- `scripts/validate_repo.sh`
- `scripts/sync_to_router.sh`

### 校验仓库

```sh
./scripts/validate_repo.sh
```

### 同步到路由器

```sh
./scripts/sync_to_router.sh 192.168.10.1 root root
```

参数依次为：

1. 路由器 IP
2. SSH 用户名
3. SSH 密码

同步脚本会：

- 上传自定义文件
- 校验 Ruby 语法
- 测试当前 OpenClash 配置
- 重启 OpenClash
- 输出最近运行日志

---

## 维护约定

后续如果要把 Surge 新增分流同步到 OpenClash，请固定按下面这条链路维护：

- `Aioneas/Surge`：规则内容主源
- `openclash/custom/aioneas_openclash_overwrite.rb`：OpenClash 侧 `proxy-groups` + `rule-providers`
- `openclash/custom/openclash_custom_rules.list`：最终规则顺序
- `public/openclash.public.reference.yaml`：公开参考配置
- `docs/rule-providers.csv`：规则映射清单。iOS 更新和 Apple Intelligence 直接订阅 ddgksf2013 的远程文本规则，两条规则优先匹配。
- `README.md` / `docs/MAINTENANCE.md`：维护说明

### 规则内容变更

如果只是改某个规则集的域名、补丁、来源：

- 优先在 `Aioneas/Surge/List/*.list` 与 `*.clash.yaml` 维护
- OpenClash 优先复用 `Aioneas/Surge` 的 Clash 版输出，避免双头维护

### 情况 1：只是调整规则顺序

直接修改：

- `openclash/custom/openclash_custom_rules.list`

说明：

- 若只是调整规则顺序、增删某个 `RULE-SET` 的位置，改这里；
- 若规则内容本身需要打补丁，优先回到 `Aioneas/Surge` 的自托管规则主源修改；
- 只有 OpenClash 专属逻辑，才直接写进这里。

### 情况 2：新增独立规则集（已有现成策略组）

按顺序操作：

1. 优先在 `Aioneas/Surge` 维护主规则源（如 `List/apple.list` / `List/apple.clash.yaml`）
2. 在 `openclash/custom/aioneas_openclash_overwrite.rb` 增加对应 `rule-provider`
3. 在 `openclash/custom/openclash_custom_rules.list` 插入对应 `RULE-SET`
4. 更新 `docs/rule-providers.csv`
5. 运行：
   - `./scripts/validate_repo.sh`
   - `./scripts/sync_to_router.sh <ip> <user> <password>`

### 情况 3：新增独立策略组

例如 Surge 新增：

- Gemini
- Perplexity
- News
- Reddit

则需要至少同时改以下几处：

1. `aioneas_openclash_overwrite.rb`：新增 `proxy-group`
2. `aioneas_openclash_overwrite.rb`：新增 `rule-provider`
3. `openclash_custom_rules.list`：新增 `RULE-SET`
4. `public/openclash.public.reference.yaml`：补参考分组
5. `README.md` / `docs/MAINTENANCE.md`：补迁移范围与维护说明

### 情况 4：仅 OpenClash 专属规则

只有当某条规则无法自然落回 `Aioneas/Surge` 主规则源，或者它就是 OpenClash 本地专属逻辑时，才考虑：

- 直接写进 `openclash_custom_rules.list`
- 或在 `ruleset/` 下维护仅供 OpenClash 使用的补充规则

默认仍然优先维护 `Aioneas/Surge` 主规则源，避免公开规则源分叉。

### 同步后验收

每次同步后，至少确认：

1. `./scripts/validate_repo.sh` 通过
2. 路由器日志出现：
   - `Tip: Start Running Aioneas OpenClash Custom Overwrite...`
   - `Info: Aioneas OpenClash overwrite applied successfully.`
   - `OpenClash Start Successful!`
3. 没有再次出现：
   - `因未找到对应的策略组或代理`
   - `AI Suite`
4. 新增分组 / `rule-provider` / `RULE-SET` 已出现在最终 `clash.yaml`

---

## 隐私与公开仓库规则

本仓库默认是 **公开版**，必须保持脱敏：

- 不上传私人订阅链接
- 不上传节点信息
- 不上传 token / 密码 / 证书
- 不上传私有本地覆盖项

如果有本地私有配置，请只保留在路由器本地，不要提交到 GitHub。

---

## 现状说明

当前方案已经在 OpenClash + Mihomo(Meta) 环境中验证通过，适合作为后续持续维护的 OpenClash 公共规则仓库。
