# hira-memes

Personal meme assets repository for [karin-plugin-hira](https://github.com/HiraHiraHiraHira/karin-plugin-hira).

## Directories

- `maodie/` — 耄耋（部分初始素材整理自 [哈基米德](https://www.hajimi.de/)）
- `dagou/` — 大狗叫
- `seal/` — 海豹

## 日常维护（推荐流程）

1. 直接在本地目录（如 `D:\AI\hira-memes`）里往对应分类文件夹拖入、删除或重命名图片（支持 `.gif / .png / .jpg / .jpeg / .webp`）。
2. 双击根目录下的 `sync-memes.bat`：
   - 自动按文件头检测并修正错误后缀（避免动图 GIF 错标成 `.jpg`）；
   - 自动清理同一分类内的重复图片（SHA-256 比对）；
   - 自动 `git add`、`git commit` 并推送到 GitHub `main` 分支。
3. 文件名不需要加数字编号；保留中文描述即可配合 `#搜表情` 直接检索。

> 提示：所有表情包素材仅供个人与社群娱乐交流使用，版权归原作者及权利人所有。
