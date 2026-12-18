# CLAUDE.md

本文件给 Claude Code 在这个仓库里干活时参考。

## 技术栈

| 层 | 技术 |
| --- | --- |
| UI | Vue 3 + Vite |
| 状态 | Pinia |
| 测试 | Vitest |

## 目录结构

    src/
      components/
      stores/
      api/
    web/

## 命令

    npm run dev       # 开发服务器，端口 5173
    npm run build     # 生产构建
    npm run test      # 单元测试
    npm run lint      # eslint

## 硬约束
- 永远不要在 TypeScript 里用 any。
- 不要直接调 fetch，走 src/api。
- 改结算接口前先问人。

## 历史
- 2026-03：从 Vue 2 迁移过来。
- 2026-05：测试从 Jest 换成 Vitest。
