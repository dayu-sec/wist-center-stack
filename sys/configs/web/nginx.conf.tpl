# wist-center-web 站点配置**模板**（handlebars，由 localize 渲染）。
# src: 本文件（sys/configs/web/nginx.conf.tpl）
# dst: configs/web/nginx.conf（sys/docker-compose.yml 把它挂到 /etc/nginx/conf.d/default.conf）
# 渲染值：configs/web/nginx.value.json（scripts/init-web-conf.sh 从环境变量 WEB_WGC_DOMAIN 生成）
#
# 职责：**终止 TLS** + 托管前端静态产物 + SPA 深链回退 + 把 /api 反代到 center 容器的**管理面**。
# 本页 nginx 在容器内 **443** 上跑 **HTTPS**：服务器证书/私钥只读挂载自站点身份
# `identity/center/control-center-server.{crt,key}`（由站点 CA 签，SAN 覆盖对外域名；见 scripts/init-center.sh），
# 宿主发布到 `${WEB_BIND_IP}:${WEB_HOST_PORT}`（默认 127.0.0.1，**内网**）。
# /api 反代到 center 容器的 **3102（管理面 listener）** —— 不是网关面的 3100：
# 两边路由白名单互斥，管理面（含 `/api/v1/admin/**`）永远不在公网上。

server {
    listen 443 ssl;
    server_name {{web_domain}};

    # 站点服务器证书（由站点 CA 签；SAN 覆盖对外域名）。由 compose 只读挂载进 /certs。
    ssl_certificate     /certs/server.crt;
    ssl_certificate_key /certs/server.key;
    ssl_protocols       TLSv1.2 TLSv1.3;

    root /usr/share/nginx/html;
    index index.html;

    # Docker 内嵌 DNS：gateway-web 容器重建/换 IP 时不必重启本容器（变量式 proxy_pass）。
    resolver 127.0.0.11 valid=3s ipv6=off;

    # 静态资源 + SPA 深链回退：找不到实体文件就交给前端路由（index.html）。
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 入口 HTML 不缓存：带 hash 的 assets 可长缓存，但 index.html 必须每次重新验证，
    # 否则升级后浏览器会继续加载旧 bundle（新包已替换、页面却看不到变化）。
    location = / {
        add_header Cache-Control "no-cache";
        try_files /index.html =404;
    }

    location = /index.html {
        add_header Cache-Control "no-cache";
    }

    # 网关控制台（gateway-web 静态产物）挂载在 `/gateways/<id>/console/`：
    # 剥掉前缀后转给 gateway-web 容器（容器内 HTTP 80）。前端按 URL 自动推导 basePath 与中心代理前缀，
    # 与 center-web 同源（同一个会话里读 center admin token）。
    location ~ ^/gateways/[^/]+/console/(.*)$ {
        set $console_upstream gateway-web;
        proxy_pass http://$console_upstream:80/$1$is_args$args;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    location ~ ^/gateways/[^/]+/console$ {
        return 301 $uri/;
    }

    # /api 反代到中心的**管理面 listener（3102）**（**https**）。proxy_pass 不带 URI、也不 rewrite —— 原样透传 /api/...。
    # 管理面不校客户端证书（浏览器没有网关证书），仍是服务器证书 TLS + Bearer admin token。
    # proxy_ssl_verify off：中心的服务器证书由站点 CA-S 签发，容器内这一跳不做链校验（同一份只读挂载身份）。
    location /api/ {
        proxy_pass https://center:3102;
        proxy_ssl_verify off;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
