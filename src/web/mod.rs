pub mod error;
pub use error::{ClientError, Error, Result};

pub mod middleware;
pub mod routes;

pub const AUTH_TOKEN: &str = "auth-token";
