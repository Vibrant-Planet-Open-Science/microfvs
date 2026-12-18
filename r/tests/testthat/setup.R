# Tests set their own credentials; ignore any a developer has exported.
withr::local_envvar(
  MICROFVS_CLIENT_ID = NA, MICROFVS_CLIENT_SECRET = NA,
  MICROFVS_API_KEY = NA, MICROFVS_TOKEN_URL = NA,
  .local_envir = testthat::teardown_env()
)
