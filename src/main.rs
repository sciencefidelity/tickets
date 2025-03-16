use std::net::SocketAddr;

use axum::{Router, middleware};
use tokio::net::TcpListener;
use tower_cookies::CookieManagerLayer;
use tracing::info;
use tracing_subscriber::EnvFilter;

use tickets::_dev_utils;
use tickets::web::middleware::{auth::ctx_resolver, response_map};
use tickets::web::routes;
use tickets::{Result, model::ModelManager};

#[tokio::main]
async fn main() -> Result<()> {
    tracing_subscriber::fmt()
        .without_time() // For early local development
        .with_target(false)
        .with_env_filter(EnvFilter::from_default_env())
        .init();

    // FOR DEV ONLY
    _dev_utils::init_dev().await;

    let mm = ModelManager::new().await?;

    // let routes_rpc =
    //     rpc::routes(mm.clone()).route_layer(middleware::from_fn(web::middleware::require_auth));

    let routes_all = Router::new()
        .merge(routes::login::routes())
        // .nest("/api", routes_rpc)
        .layer(middleware::map_response(response_map))
        .layer(middleware::from_fn_with_state(mm.clone(), ctx_resolver))
        .layer(CookieManagerLayer::new())
        .fallback_service(routes::serve_dir());

    let addr = SocketAddr::from(([127, 0, 0, 1], 8080));
    let listener = TcpListener::bind(addr)
        .await
        .expect("failed to bind address");

    info!("{:<12} - {addr}\n", "LISTENING");
    axum::serve(listener, routes_all.into_make_service())
        .await
        .unwrap();

    Ok(())
}
