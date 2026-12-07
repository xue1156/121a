#!/bin/bash
# ============================================================
# NoSQL 大作业 - Redis 方向 命令清单（可复现）
# 业务场景：博客系统的热门文章排行 + 缓存
# 使用三种数据类型：String、Hash、ZSet（作业要求至少三种）
# 运行方式：先启动 redis-server，再 bash commands.sh
# 密码：123456
# ============================================================

# rc 函数：回显命令 + 执行（--no-auth-warning 屏蔽密码告警）
rc() {
  echo "\$ redis-cli $*"
  redis-cli -a 123456 --no-auth-warning "$@"
}

echo "################ 一、连接测试 ################"
rc PING

echo ""
echo "################ 二、字符串 String：文章详情缓存 + 阅读量计数 ################"
# 缓存一篇文章的 JSON，有效期 3600 秒
rc SET cache:article:1 '{"id":1,"title":"Redis入门","author":"张三"}' EX 3600
rc GET cache:article:1
rc TTL cache:article:1
# 阅读量计数器
rc SET article:pv:1 0
rc INCR article:pv:1
rc INCR article:pv:1
rc INCR article:pv:1
rc GET article:pv:1

echo ""
echo "################ 三、散列 Hash：文章元数据 ################"
rc HSET article:1 title "Redis入门" author "张三" category "数据库" view 0
rc HGETALL article:1
rc HINCRBY article:1 view 5
rc HGET article:1 view

echo ""
echo "################ 四、有序集合 ZSet：热门文章排行榜 ################"
rc ZADD hot:articles 120 "文章A" 350 "文章B" 80 "文章C" 500 "文章D" 260 "文章E"
rc ZREVRANGE hot:articles 0 9 WITHSCORES
# 文章C 获得 200 次热度，排名上升
rc ZINCRBY hot:articles 200 "文章C"
rc ZREVRANGE hot:articles 0 2 WITHSCORES
rc ZRANK hot:articles "文章C"

echo ""
echo "################ 五、TTL 与过期策略 ################"
rc SET cache:temp "临时数据" EX 10
rc TTL cache:temp
rc EXPIRE article:pv:1 60
rc TTL article:pv:1
rc PERSIST article:pv:1
rc TTL article:pv:1

echo ""
echo "################ 六、业务功能闭环：热门文章 Top3 ################"
echo "---- 应用逻辑：先读缓存，缓存没有再从排行榜取并回填缓存 ----"
rc GET cache:top3
rc ZREVRANGE hot:articles 0 2 WITHSCORES
rc SET cache:top3 "文章D:500,文章B:350,文章C:280"
rc GET cache:top3

echo ""
echo "################ 七、通用命令 ################"
rc DBSIZE
rc TYPE hot:articles
echo "===== 全部命令执行完毕 ====="
