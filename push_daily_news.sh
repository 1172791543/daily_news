#!/bin/bash
# 定时把「旺旺每日资讯」仓库推送到 GitHub
# 由 launchd 任务 com.wangwang.dailynews.push 每 30 分钟调用（绕过 WorkBuddy 沙箱代理）
REPO="/Users/00564029/PycharmProjects/daily_news/wangwang-daily-news-app"
LOG="/tmp/daily_news_push.log"

cd "$REPO" || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] repo not found" >> "$LOG"; exit 0; }

# 仅在本地存在未推送到 origin/main 的提交时才推送（无变更则为空操作）
AHEAD=$(git rev-list --count origin/main..HEAD 2>/dev/null)
if [ -z "$AHEAD" ]; then
  # origin/main 引用不存在或网络异常，尝试直接 push，让 git 自行判断
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] origin/main 引用缺失，尝试直接 push" >> "$LOG"
  git push origin main >> "$LOG" 2>&1
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] push exit=$?" >> "$LOG"
elif [ "$AHEAD" -gt 0 ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 有待推送提交 $AHEAD 个，执行 push" >> "$LOG"
  git push origin main >> "$LOG" 2>&1
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] push exit=$?" >> "$LOG"
else
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 无待推送提交，跳过" >> "$LOG"
fi
