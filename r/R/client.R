#' Client for a MicroFVS web service
#'
#' @description
#' Calls the endpoints of a MicroFVS service, mirroring the Python
#' `microfvs.client.MicroFvsClient`.
#'
#' @examples
#' \dontrun{
#' client <- MicroFvsClient$new("http://localhost:8080")
#' client$healthcheck()
#'
#' # The hosted service: credentials from the MICROFVS_* environment
#' # variables.
#' client <- MicroFvsClient$new("https://api.example.com/microfvs")
#' client$treatments()
#' # KCP and keyfile text has newlines; cat() prints them as line breaks.
#' cat(client$treatment("06-03"))
#' cat(client$template()$template)
#' cat(client$keyfile(variant = "PN", stand_id = "S1"))
#' }
#' @importFrom httr2 request
#' @importFrom R6 R6Class
#' @export
MicroFvsClient <- R6::R6Class(
  "MicroFvsClient",
  public = list(
    #' @field base_url Root URL of the service, without a trailing slash,
    #'   e.g. `http://localhost:8080`.
    base_url = NULL,

    #' @description Creates a client.
    #'
    #' Pass all four credentials (or set their environment variables) to
    #' call the hosted service; pass none, or `auth = FALSE`, for an
    #' unauthenticated service such as a local container.
    #'
    #' The client secret, API key, and access token are not stored on the
    #' client, so `saveRDS()` and `.RData` files do not contain them. A
    #' client restored from such a file reads its credentials from the
    #' environment variables again; if they were passed as arguments,
    #' create the client again.
    #' @param base_url Root URL of the service. Falls back to the
    #'   `MICROFVS_BASE_URL` environment variable.
    #' @param client_id Cognito app client ID. Falls back to
    #'   `MICROFVS_CLIENT_ID`.
    #' @param client_secret Cognito app client secret. Falls back to
    #'   `MICROFVS_CLIENT_SECRET`.
    #' @param api_key API Gateway key, sent as `x-api-key`. Falls back to
    #'   `MICROFVS_API_KEY`.
    #' @param token_url Cognito OAuth2 token endpoint. Falls back to
    #'   `MICROFVS_TOKEN_URL`.
    #' @param scope OAuth2 scope requested with each token.
    #' @param auth If `FALSE`, send no credentials, ignoring any passed in
    #'   or set in the environment.
    #' @param timeout Seconds to wait for each request.
    initialize = function(base_url = NULL, client_id = NULL,
                          client_secret = NULL, api_key = NULL,
                          token_url = NULL, scope = "microfvs-api/read",
                          auth = TRUE, timeout = 30) {
      if (is.null(base_url)) base_url <- Sys.getenv("MICROFVS_BASE_URL")
      if (!nzchar(base_url)) {
        stop("Pass base_url or set MICROFVS_BASE_URL.", call. = FALSE)
      }
      self$base_url <- sub("/+$", "", base_url)
      private$timeout <- timeout
      if (!auth) return(invisible(self))

      creds <- resolve_credentials(list(
        client_id = client_id, client_secret = client_secret,
        api_key = api_key, token_url = token_url
      ))
      if (is.null(creds)) return(invisible(self))
      insecure <- Filter(
        function(u) !startsWith(u, "https://"),
        c(self$base_url, creds$token_url)
      )
      if (length(insecure) > 0) {
        stop(
          "Credentials are only sent over https, not to ",
          paste(insecure, collapse = ", "),
          "; use https URLs, or pass auth = FALSE for a local service.",
          call. = FALSE
        )
      }
      private$auth <- list(
        # tempfile() names are random without touching the user's RNG.
        id = basename(tempfile("client")),
        client_id = creds$client_id,
        token_url = creds$token_url,
        scope = scope,
        secrets_from_env = is.null(client_secret) && is.null(api_key)
      )
      store_secrets(private$auth$id, creds$client_secret, creds$api_key)
    },

    #' @description Prints the base URL and whether auth is on.
    #' @param ... Ignored.
    print = function(...) {
      cat("<MicroFvsClient>", self$base_url, "\n")
      cat("  auth:", if (is.null(private$auth)) "none" else
        paste("Cognito client", private$auth$client_id), "\n")
      invisible(self)
    },

    #' @description Returns the service's liveness status.
    #' @return A list, e.g. `list(status = "ok")`.
    healthcheck = function() {
      httr2::resp_body_json(private$request("GET", "healthcheck"))
    },

    #' @description Returns the versions of FVS running in the service.
    #' @return A named list of version strings.
    version = function() {
      httr2::resp_body_json(private$request("GET", "version"))
    },

    #' @description Returns the default keyfile template and its
    #'   parameters.
    #' @return A list with `template` (a string) and `template_params`.
    #'   Print the template with `cat()` to see its line breaks.
    template = function() {
      httr2::resp_body_json(private$request("GET", "template"))
    },

    #' @description Returns all USFS treatment codes known to the service.
    #' @return A character vector.
    treatments = function() {
      body <- httr2::resp_body_json(private$request("GET", "treatments"))
      unlist(body[["USFS Treatments"]])
    },

    #' @description Returns the KCP content for a USFS treatment code.
    #' @param code Treatment code, e.g. `"06-03"`.
    #' @return A string. Print it with `cat()` to see its line breaks.
    treatment = function(code) {
      path <- paste0("treatments/", utils::URLencode(code, reserved = TRUE))
      httr2::resp_body_string(private$request("GET", path))
    },

    #' @description Renders an FVS keyfile on the service. Optional
    #'   arguments left `NULL` use the service's defaults.
    #' @param variant Regional FVS variant code, e.g. `"PN"`.
    #' @param stand_id Stand identifier.
    #' @param template Jinja2 FVS keyfile template.
    #' @param template_params Named list of template variables.
    #' @param treatments Character vector of treatment codes, or a list of
    #'   events, each a list with `name` and `content`.
    #' @param disturbances Disturbance codes or events, like `treatments`.
    #' @return The keyfile as a string. Print it with `cat()` to see its
    #'   line breaks.
    keyfile = function(variant, stand_id, template = NULL,
                       template_params = NULL, treatments = NULL,
                       disturbances = NULL) {
      body <- request_body(
        variant = variant,
        stand_id = stand_id,
        template = template,
        template_params = template_params,
        treatments = treatments,
        disturbances = disturbances
      )
      httr2::resp_body_string(private$request("POST", "keyfile", body))
    },

    #' @description Runs FVS on a single stand on the service. Optional
    #'   arguments left `NULL` use the service's defaults (e.g. no
    #'   `tree_init` simulates bare ground). The service validates the
    #'   inputs and reports every problem at once.
    #' @param stand_init One-row data frame (or named list) of stand
    #'   data, with column names matching the FVS_StandInit fields, e.g.
    #'   `stand_id`, `variant`, `inv_year`.
    #' @param tree_init Data frame of tree records for the stand, one row
    #'   per tree, e.g. `stand_id`, `species`, `diameter`.
    #' @param template,template_params,treatments,disturbances As for
    #'   `$keyfile()`.
    #' @param stand_stock_params Named list controlling the
    #'   Stand-and-Stock table, e.g. `list(dbh_class = 2)`.
    #' @return A `microfvs_result`: a list with the run's metadata
    #'   (`return_code`, `keyfile`, `outfile`, ...) and `fvs_data`, a named
    #'   list of data frames, one per FVS output table. Print `keyfile`
    #'   and `outfile` with `cat()` to see their line breaks.
    run = function(stand_init, tree_init = NULL, template = NULL,
                   template_params = NULL, treatments = NULL,
                   disturbances = NULL, stand_stock_params = NULL) {
      if (is.data.frame(stand_init)) {
        if (nrow(stand_init) != 1) {
          stop("stand_init must have exactly one row.", call. = FALSE)
        }
        stand_init <- as.list(stand_init)
      }
      if (!is.null(tree_init)) tree_init <- list(trees = tree_init)
      body <- request_body(
        stand_init = stand_init,
        tree_init = tree_init,
        template = template,
        template_params = template_params,
        treatments = treatments,
        disturbances = disturbances,
        stand_stock_params = stand_stock_params
      )
      result <- httr2::resp_body_json(
        private$request("POST", "run", body),
        simplifyVector = TRUE
      )
      result$fvs_data <- lapply(result$fvs_data, as.data.frame)
      structure(result, class = "microfvs_result")
    }
  ),
  private = list(
    timeout = NULL,
    # Non-secret auth settings; the secrets are in `credential_store`.
    auth = NULL,

    request = function(method, path, body = NULL) {
      url <- paste0(self$base_url, "/", path)
      req <- httr2::request(url)
      req <- httr2::req_method(req, method)
      if (!is.null(body)) req <- httr2::req_body_json(req, body)
      if (is.null(private$auth)) {
        resp <- private$perform(req)
      } else {
        if (!startsWith(url, "https://")) { # e.g. base_url changed later
          stop("Credentials are only sent over https, not to ", url,
               call. = FALSE)
        }
        s <- private$secrets()
        fetched <- is.null(s$token) || Sys.time() >= s$expires_at
        if (fetched) private$fetch_token(s)
        resp <- private$perform(with_credentials(req, s))
        # A token fetched just now failing again means bad config.
        if (httr2::resp_status(resp) == 401 && !fetched) {
          private$fetch_token(s)
          resp <- private$perform(with_credentials(req, s))
        }
      }
      if (httr2::resp_is_error(resp)) {
        abort_for_status(resp, method, url)
      }
      resp
    },

    perform = function(req) {
      req <- httr2::req_timeout(req, private$timeout)
      # A redirect would carry x-api-key to another origin.
      req <- httr2::req_options(req, followlocation = FALSE)
      req <- httr2::req_error(req, is_error = function(resp) FALSE)
      httr2::req_perform(req)
    },

    # The secrets for this client, read again from the environment if
    # the client was restored from a file.
    secrets = function() {
      id <- private$auth$id
      if (is.null(credential_store[[id]])) {
        if (!private$auth$secrets_from_env) {
          stop("Credentials aren't saved with the client; create it again.",
               call. = FALSE)
        }
        creds <- resolve_credentials(list(
          client_id = private$auth$client_id, token_url = private$auth$token_url
        ))
        if (is.null(creds)) {
          stop("Set MICROFVS_CLIENT_SECRET and MICROFVS_API_KEY.",
               call. = FALSE)
        }
        store_secrets(id, creds$client_secret, creds$api_key)
      }
      credential_store[[id]]
    },

    fetch_token = function(s) {
      a <- private$auth
      req <- httr2::request(a$token_url)
      req <- httr2::req_auth_basic(req, a$client_id, s$client_secret)
      req <- httr2::req_body_form(
        req, grant_type = "client_credentials", scope = a$scope
      )
      resp <- private$perform(req)
      if (httr2::resp_is_error(resp)) {
        text <- tryCatch(httr2::resp_body_string(resp), error = function(e) "")
        rlang::abort(
          sprintf("%d error fetching a token from %s: %s",
                  httr2::resp_status(resp), a$token_url, substr(text, 1, 500)),
          class = "microfvs_http_error", status = httr2::resp_status(resp),
          call = NULL
        )
      }
      body <- httr2::resp_body_json(resp)
      s$token <- body$access_token
      s$expires_at <- Sys.time() + body$expires_in - 60 # refresh margin
    }
  )
)

# Secrets by client id. Saving a client saves only a reference to this
# package environment, not its contents, so secrets never reach a file.
# Entries stay until the session ends, which is fine for a few clients.
credential_store <- new.env(parent = emptyenv())

store_secrets <- function(id, client_secret, api_key) {
  s <- new.env(parent = emptyenv())
  s$client_secret <- client_secret
  s$api_key <- api_key
  credential_store[[id]] <- s
}

credential_env_vars <- c(
  client_id = "MICROFVS_CLIENT_ID",
  client_secret = "MICROFVS_CLIENT_SECRET",
  api_key = "MICROFVS_API_KEY",
  token_url = "MICROFVS_TOKEN_URL"
)

# Fills each credential not given from its environment variable. Returns
# NULL if none is set, and errors if only some are.
resolve_credentials <- function(creds) {
  values <- lapply(names(credential_env_vars), function(name) {
    value <- creds[[name]]
    if (is.null(value) || !nzchar(value)) Sys.getenv(credential_env_vars[[name]])
    else value
  })
  names(values) <- names(credential_env_vars)
  missing <- !vapply(values, nzchar, logical(1))
  if (all(missing)) return(NULL)
  if (any(missing)) {
    stop("Incomplete credentials; pass or set ",
         paste(credential_env_vars[missing], collapse = ", "), ".",
         call. = FALSE)
  }
  values
}

with_credentials <- function(req, s) {
  req <- httr2::req_auth_bearer_token(req, s$token)
  httr2::req_headers(req, `x-api-key` = s$api_key, .redact = "x-api-key")
}

#' @export
print.microfvs_result <- function(x, ...) {
  cat("<microfvs_result>", x$name, "\n")
  cat("  variant:", x$fvs_variant, " stand:", x$stand_id,
      " return code:", x$return_code, "\n")
  rows <- vapply(x$fvs_data, nrow, integer(1))
  cat("  fvs_data:", paste0(names(rows), " (", rows, ")", collapse = ", "),
      "\n")
  invisible(x)
}

# Leaves out NULL arguments, so the service uses its defaults; sending
# null would fail validation for fields like tree_init.
request_body <- function(...) {
  body <- Filter(Negate(is.null), list(...))
  # A single code would otherwise be sent as a string, not a list.
  for (key in intersect(c("treatments", "disturbances"), names(body))) {
    body[[key]] <- as.list(body[[key]])
  }
  body
}

abort_for_status <- function(resp, method, url) {
  status <- httr2::resp_status(resp)
  body <- tryCatch(httr2::resp_body_json(resp), error = function(e) NULL)
  classes <- "microfvs_http_error"

  if (status == 422 && is.list(body) && !is.null(body$missing_required)) {
    rlang::abort(
      body$detail,
      class = c("microfvs_template_error", classes),
      template_variables = unlist(body$template_variables),
      provided_variables = unlist(body$provided_variables),
      missing_required = unlist(body$missing_required),
      missing_optional = unlist(body$missing_optional),
      call = NULL
    )
  }
  if (status == 422 && is.list(body) && is.list(body$detail)) {
    problems <- vapply(body$detail, format_problem, "")
    names(problems) <- rep("x", length(problems))
    rlang::abort(
      c("MicroFVS rejected the request (HTTP 422).", problems),
      class = c("microfvs_validation_error", classes),
      detail = body$detail,
      call = NULL
    )
  }

  msg <- sprintf("%d error for %s %s", status, method, url)
  if (status == 403) {
    msg <- paste0(
      msg, ". Check the x-api-key header and that the URL includes the ",
      "service's path prefix (e.g. /microfvs)"
    )
  }
  text <- tryCatch(httr2::resp_body_string(resp), error = function(e) "")
  if (nzchar(text)) msg <- paste0(msg, ": ", substr(text, 1, 500))
  rlang::abort(msg, class = classes, status = status, call = NULL)
}

# Formats one FastAPI validation error, e.g.
# "tree_init row 1, diameter: Input should be greater than 0 (got -1)".
format_problem <- function(problem) {
  parts <- vapply(problem$loc[-1], function(p) { # drop "body"
    if (is.numeric(p)) sprintf("[[%d]]", p + 1) else paste0("$", p)
  }, "")
  where <- sub("^\\$", "", paste(parts, collapse = ""))
  where <- sub("\\$trees\\[\\[(\\d+)\\]\\]\\$", " row \\1, ", where)
  got <- problem$input
  got <- if (is.atomic(got) && length(got) == 1) {
    quote <- if (is.character(got)) '"' else ""
    sprintf(" (got %s)", encodeString(as.character(got), quote = quote))
  }
  paste0(if (nzchar(where)) paste0(where, ": "), problem$msg, got)
}
