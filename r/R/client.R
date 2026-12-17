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
#' client$treatments()
#' # KCP and keyfile text has newlines; cat() prints them as line breaks.
#' cat(client$treatment("06-03"))
#' cat(client$template()$template)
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
    #' @param base_url Root URL of the service. Falls back to the
    #'   `MICROFVS_BASE_URL` environment variable.
    #' @param timeout Seconds to wait for each request.
    initialize = function(base_url = NULL, timeout = 30) {
      if (is.null(base_url)) base_url <- Sys.getenv("MICROFVS_BASE_URL")
      if (!nzchar(base_url)) {
        stop("Pass base_url or set MICROFVS_BASE_URL.", call. = FALSE)
      }
      self$base_url <- sub("/+$", "", base_url)
      private$timeout <- timeout
    },

    #' @description Returns the service's liveness status.
    #' @return A list, e.g. `list(status = "ok")`.
    healthcheck = function() {
      httr2::resp_body_json(private$request("healthcheck"))
    },

    #' @description Returns the versions of FVS running in the service.
    #' @return A named list of version strings.
    version = function() {
      httr2::resp_body_json(private$request("version"))
    },

    #' @description Returns the default keyfile template and its
    #'   parameters.
    #' @return A list with `template` (a string) and `template_params`.
    #'   Print the template with `cat()` to see its line breaks.
    template = function() {
      httr2::resp_body_json(private$request("template"))
    },

    #' @description Returns all USFS treatment codes known to the service.
    #' @return A character vector.
    treatments = function() {
      body <- httr2::resp_body_json(private$request("treatments"))
      unlist(body[["USFS Treatments"]])
    },

    #' @description Returns the KCP content for a USFS treatment code.
    #' @param code Treatment code, e.g. `"06-03"`.
    #' @return A string. Print it with `cat()` to see its line breaks.
    treatment = function(code) {
      path <- paste0("treatments/", utils::URLencode(code, reserved = TRUE))
      httr2::resp_body_string(private$request(path))
    }
  ),
  private = list(
    timeout = NULL,

    request = function(path) {
      req <- httr2::request(paste0(self$base_url, "/", path))
      req <- httr2::req_timeout(req, private$timeout)
      httr2::req_perform(req)
    }
  )
)
