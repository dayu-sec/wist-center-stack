//! 栈级配置检查（`wist-stackcheck`，center-stack）。
//!
//! 判据的**逻辑**全在 `wist-stackcheck-core`；本栈只提供两样东西：
//! - `sys/setting/schema.yml`（路径 / 渲染对 / 挂载对 / 身份文件 / TLS 面 / 域名 / 变量关系）；
//! - [`run_with`] 的编排 —— 哪些组在什么时机跑。
//!
//! 输出对齐 `gops run diagnose` 的 Flow Result v1（`schema_version` + `checks[]`）。

#[cfg(test)]
mod tests;

pub use wist_stackcheck_core::checks::*;
pub use wist_stackcheck_core::schema::{self as schema_api, Schema};
pub use wist_stackcheck_core::{Finding, Options, Stack, Status};

/// 跑本栈的全部检查。顺序固定（输出可 diff、可回归）。
pub fn run_with(stack: &Stack, options: &Options) -> Vec<Finding> {
    let vars = Vars::load(stack);
    // 契约读不到时 `values.*` 已经报 `values.schema`（阻断）；这里退化成空契约，
    // 各判据各自「未声明即跳过」，不在每条上再刷一遍「读不到契约」。
    let schema = schema_api::load(stack).unwrap_or_default();

    let mut out = Vec::new();
    if options.wants("config")
        && let Some(err) = &vars.error
    {
        out.push(
            Finding::fail("config.vars", "读不到系统变量", err.clone())
                .with_hint("先跑一次 `gops sys localize`（生成 .env / sys/merged_vars.yml）再检查"),
        );
    }

    if options.wants("values") {
        out.extend(wist_stackcheck_core::values::group(stack, &vars));
    }

    // 闸门模式（localize 末尾）与 diagnose 第二轮跳过：见 `stamp::SKIP_ENV`。
    if options.wants("stamp") && !wist_stackcheck_core::stamp::skipped() {
        out.extend(wist_stackcheck_core::stamp::group(stack));
    }

    if options.wants("render") {
        out.extend(render_freshness(stack, &schema));
        out.extend(render_placeholders(stack, &schema));
    }
    if options.wants("domain") {
        out.extend(domain_configured(&vars, &schema.domains));
    }
    if options.wants("secret") {
        out.extend(secret_perms(stack, &schema));
        out.extend(private_key_mode(stack, &schema));
    }
    if options.wants("identity") {
        out.extend(identity_files(stack, &schema));
    }
    if options.wants("tls") {
        out.extend(tls_certificate(stack, &vars, &schema));
    }
    if options.wants("layout") {
        out.extend(layout_mounts(stack, &vars, &schema));
        out.extend(public_url(stack, &vars, &schema, &schema.domains));
    }
    if options.wants("database") {
        out.extend(database_initdb(stack, &schema));
    }
    if options.wants("port") {
        out.push(wist_stackcheck_core::net::port_unique(stack, &vars));
        out.extend(ports_available(stack, &vars, &schema));
    }
    if options.wants("image") {
        out.extend(image_reachable(stack, &vars, &schema, options.offline));
    }

    // `dns.face` 要网络，而且解析超时不可控 —— 只在显式 `--only dns` 时跑
    // （`flow diagnose` 单独一轮；localize 不跑，不能拖慢部署）。
    if options.only.as_deref() == Some("dns") {
        out.push(wist_stackcheck_core::net::dns_faces(stack, &vars));
    }
    out
}
