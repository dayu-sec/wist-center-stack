# wist-gateway-web（网关控制台）在 center-stack 内的静态站点配置。
# 只监容器内 HTTP 80；TLS 与 `/gateways/<id>/console/` 路径由 web 的 nginx 反代。
# 镜像内只有静态产物（/usr/share/nginx/html），不烘焙站点配置。
server {
    listen 80;
    server_name _;

    root /usr/share/nginx/html;
    index index.html;

    # 静态资源 + SPA 深链回退。
    location / {
        try_files $uri $uri/ /index.html;
    }

    location = /index.html {
        add_header Cache-Control "no-cache";
    }
}
