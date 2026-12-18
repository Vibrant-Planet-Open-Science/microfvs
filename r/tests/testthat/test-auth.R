creds <- list(
  client_id = "cid", client_secret = "csecret", api_key = "akey",
  token_url = "https://auth.example/oauth2/token"
)
new_client <- function(...) {
  do.call(MicroFvsClient$new, c(list("https://svc.example", ...), creds))
}

# Mocks the token endpoint and the service; `service` gets the request and
# the call count and returns a status. Returns the requests sent.
mock_auth <- function(service = function(req, n) 200L, expires_in = 3600,
                      env = parent.frame()) {
  log <- new.env()
  log$token <- list()
  log$api <- list()
  httr2::local_mocked_responses(function(req) {
    if (startsWith(req$url, creds$token_url)) {
      log$token <- c(log$token, list(req))
      n <- length(log$token)
      return(httr2::response_json(body = list(
        access_token = paste0("tok", n), expires_in = expires_in
      )))
    }
    log$api <- c(log$api, list(req))
    status <- service(req, length(log$api))
    httr2::response_json(status, body = list(status = "ok"))
  }, env = env)
  log
}

# httr2 >= 1.2 hides redacted values behind req_get_headers(); older
# versions store them as plain strings.
header <- function(req, name) {
  if (exists("req_get_headers", asNamespace("httr2"))) {
    httr2::req_get_headers(req, "reveal")[[name]]
  } else {
    unclass(req$headers)[[name]]
  }
}

test_that("requests carry a cached bearer token and the API key", {
  log <- mock_auth()
  client <- new_client()
  client$healthcheck()
  client$version()

  expect_length(log$token, 1)
  tok <- log$token[[1]]
  expect_equal(header(tok, "Authorization"),
               paste("Basic", jsonlite::base64_enc("cid:csecret")))
  expect_equal(tok$body$data$grant_type, I("client_credentials"))
  expect_equal(tok$body$data$scope, I("microfvs-api%2Fread")) # form-encoded
  for (req in log$api) {
    expect_equal(header(req, "Authorization"), "Bearer tok1")
    expect_equal(header(req, "x-api-key"), "akey")
    expect_false(req$options$followlocation)
  }
  # httr2 prints requests to stdout or, in older versions, as messages.
  out <- capture.output(msg <- capture.output(print(log$api[[1]]), type = "message"))
  expect_match(paste(c(out, msg), collapse = "\n"), "x-api-key *: <REDACTED>")
})

test_that("a token near expiry is fetched again", {
  log <- mock_auth(expires_in = 30) # inside the 60 s refresh margin
  client <- new_client()
  client$healthcheck()
  client$healthcheck()
  expect_length(log$token, 2)
})

test_that("a 401 on a cached token fetches a new one and retries once", {
  log <- mock_auth(function(req, n) if (n == 2) 401L else 200L)
  client <- new_client()
  client$healthcheck()
  expect_equal(client$healthcheck(), list(status = "ok"))
  expect_length(log$token, 2)
  expect_equal(header(log$api[[3]], "Authorization"), "Bearer tok2")
})

test_that("a 401 on a fresh token is an error, not a loop", {
  log <- mock_auth(function(req, n) 401L)
  expect_error(new_client()$healthcheck(), class = "microfvs_http_error")
  expect_length(log$token, 1)
})

test_that("a failed token request is an error without the secret", {
  httr2::local_mocked_responses(function(req) {
    httr2::response(400L, body = charToRaw("invalid_client"))
  })
  err <- expect_error(new_client()$healthcheck(), class = "microfvs_http_error")
  expect_match(conditionMessage(err), "400 error fetching a token from https://auth.example")
  expect_no_match(conditionMessage(err), "csecret")
})

test_that("credentials come from the environment, all or none", {
  withr::local_envvar(
    MICROFVS_CLIENT_ID = "cid", MICROFVS_CLIENT_SECRET = "csecret",
    MICROFVS_API_KEY = NA, MICROFVS_TOKEN_URL = NA
  )
  expect_error(
    MicroFvsClient$new("https://svc.example"),
    "Incomplete credentials; pass or set MICROFVS_API_KEY, MICROFVS_TOKEN_URL."
  )
  client <- MicroFvsClient$new("http://localhost:8080", auth = FALSE)
  expect_output(print(client), "auth: none")
})

test_that("credentials are only sent over https", {
  expect_error(
    do.call(MicroFvsClient$new, c(list("http://svc.example"), creds)),
    "only sent over https, not to http://svc.example"
  )
  client <- new_client()
  client$base_url <- "http://svc.example"
  expect_error(client$healthcheck(), "only sent over https")
})

test_that("secrets are not saved with the client", {
  client <- new_client()
  saved <- rawToChar(serialize(client, NULL, ascii = TRUE))
  expect_no_match(saved, "csecret|akey")
  expect_output(print(client), "auth: Cognito client cid")
})

test_that("a restored client rereads env credentials, not argument ones", {
  restore <- function(client) {
    copy <- unserialize(serialize(client, NULL))
    # A new session has none of the stored secrets.
    rm(list = ls(credential_store), envir = credential_store)
    copy
  }
  log <- mock_auth()
  expect_error(restore(new_client())$healthcheck(), "create it again")

  withr::local_envvar(
    MICROFVS_CLIENT_ID = "cid", MICROFVS_CLIENT_SECRET = "csecret",
    MICROFVS_API_KEY = "akey", MICROFVS_TOKEN_URL = creds$token_url
  )
  restored <- restore(MicroFvsClient$new("https://svc.example"))
  expect_equal(restored$healthcheck(), list(status = "ok"))
  expect_equal(header(log$api[[1]], "x-api-key"), "akey")
})
