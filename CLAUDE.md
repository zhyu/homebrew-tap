# homebrew-tap

三个 `Update …` workflow 各自把源仓库的 nightly 校验后镜像到本仓库的 release，再更新 `Formula/` 并推送到 `main`。它们只手动触发，定期运行已关闭，除非用户明确要求，不要重新打开。运行它们会发布内容，不要拿来做测试。

三个 workflow 的结构基本相同，改其中一个的公共步骤时要同步另外两个。GitHub 的读取请求统一走 `.github/scripts/github-get.sh`，推送走 `.github/scripts/push-main.sh`。

## CI 偶发失败

没有任何改动时，workflow 也偶尔会失败，过一会儿重跑就通过。2026 年 7 月到 12 月的 517 次运行里有 13 次失败：

- 10 次是 `curl` 退出码 22。日志还在的 4 次都是 HTTP 403。当时请求 GitHub API 没带 token，最可能是撞上了 runner 共享 IP 的匿名限流，而 `curl --retry` 不重试 403。
- 3 次是退出码 1，都集中在 2026-07-16 的一小时内，前后代码没有改动。日志已过期，原因不明。

现在请求都带 token。网络错误、HTTP 408、429、5xx 和限流类 403 最多重试 4 次，间隔 5、15、30、60 秒。获取和推送 `main` 最多重试 3 次。

## 失败后怎么判断

先看失败步骤最后几行日志：

- `failed after N attempts`、`GitHub asks to wait`、`Failed to update the tap`：多半是偶发问题。查一下 https://www.githubstatus.com ，过一会儿重跑。连续两次失败就当成真正的错误查。
- `not a rate limit`、HTTP 401 或 404：权限、地址或源仓库的 release 有问题，重跑没用。
- `test` 或 `[[ … ]]` 直接退出、没有报错文字：校验没通过，例如大小、SHA-256、tag 与 release 不一致。如果源仓库当时正在发布 nightly，等它发布完再跑一次；否则查源仓库的 release，不要放宽校验。
- `Refusing to replace an incomplete mirror`：formula 正在引用的镜像不完整，需要人工处理。
- `Formula update conflicts`：`main` 上有冲突的 formula 改动，需要人工处理。

`gh release create` 和 `gh release delete` 故意不自动重试，因为中途失败时不知道写到了哪一步。重跑会检查镜像是否完整，并重建没有被 formula 引用的残缺镜像。

运行成功但 formula 没更新时，看日志里有没有 `two-minute publication quiet window`：源 release 发布不到两分钟会直接跳过，等两分钟再跑。

不要为了让 CI 通过而重试或跳过校验步骤。
