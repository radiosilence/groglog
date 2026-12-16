//! groglog.io. Every page is rendered once at startup and served from memory;
//! `sdo build` crawls the result into `dist/`.

mod compare;

use askama::Template;
use axum::Router;
use axum::response::Html;
use axum::routing::get;
use sando::Assets;

sando::include_config!();

#[derive(Template)]
#[template(path = "index.html")]
struct Index<'a> {
    assets: &'a Assets,
    origin: &'a str,
    apps: Vec<(&'static str, [compare::Cell; 3])>,
}

#[derive(Template)]
#[template(path = "compare.html")]
struct Compare<'a> {
    assets: &'a Assets,
    origin: &'a str,
    checked: &'a str,
    free: compare::Table,
    paid: compare::Table,
}

#[derive(Template)]
#[template(path = "privacy.html")]
struct Privacy<'a> {
    assets: &'a Assets,
    origin: &'a str,
}

#[derive(Template)]
#[template(path = "support.html")]
struct Support<'a> {
    assets: &'a Assets,
    origin: &'a str,
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    let assets = &Assets::from_env()?;
    let origin = ORIGIN;
    // The apps and their store listings link to /privacy.html and /support.html, so those addresses are permanent.
    let pages = [
        (
            "/",
            Index {
                assets,
                origin,
                apps: compare::brief(),
            }
            .render()?,
        ),
        (
            "/compare/",
            Compare {
                assets,
                origin,
                checked: compare::CHECKED,
                free: compare::free(),
                paid: compare::paid(),
            }
            .render()?,
        ),
        ("/privacy.html", Privacy { assets, origin }.render()?),
        ("/support.html", Support { assets, origin }.render()?),
    ];

    let mut app = Router::new().route("/healthz", get(|| async { "ok" }));
    for (path, html) in pages {
        app = app.route(path, get(move || async move { Html(html) }));
    }
    let app = app.fallback_service(assets.service());

    axum::serve(sando::listener().await?, app)
        .with_graceful_shutdown(shutdown())
        .await?;
    Ok(())
}

/// SIGINT or SIGTERM: `sdo build` ends the app with SIGINT once its crawl is
/// done.
async fn shutdown() {
    let mut terminate = tokio::signal::unix::signal(tokio::signal::unix::SignalKind::terminate())
        .expect("installing a SIGTERM handler");
    tokio::select! {
        _ = tokio::signal::ctrl_c() => {}
        _ = terminate.recv() => {}
    }
}
