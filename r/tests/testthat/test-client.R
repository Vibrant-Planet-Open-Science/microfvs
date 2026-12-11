test_that("base_url comes from the argument or the environment", {
  withr::local_envvar(MICROFVS_BASE_URL = "http://env.example/")
  expect_equal(MicroFvsClient$new()$base_url, "http://env.example")
  expect_equal(
    MicroFvsClient$new("http://arg.example//")$base_url,
    "http://arg.example"
  )
})

test_that("a missing base_url is an error", {
  withr::local_envvar(MICROFVS_BASE_URL = NA)
  expect_error(MicroFvsClient$new(), "MICROFVS_BASE_URL")
})

test_that("each method calls its endpoint and parses the body", {
  httr2::local_mocked_responses(function(req) {
    switch(sub("^http://svc.example/", "", req$url),
      healthcheck = httr2::response_json(body = list(status = "ok")),
      version = httr2::response_json(body = list(`Pacific Northwest Coast (PN)` = "2027.1.1")),
      template = httr2::response_json(body = list(template = "STDIDENT", template_params = list())),
      treatments = httr2::response_json(body = list(`USFS Treatments` = list("01-01", "06-03"))),
      `treatments/06-03` = httr2::response(body = charToRaw("THINBTA")),
      httr2::response(404)
    )
  })
  client <- MicroFvsClient$new("http://svc.example")

  expect_equal(client$healthcheck(), list(status = "ok"))
  expect_equal(client$version(), list(`Pacific Northwest Coast (PN)` = "2027.1.1"))
  expect_equal(client$template()$template, "STDIDENT")
  expect_equal(client$treatments(), c("01-01", "06-03"))
  expect_equal(client$treatment("06-03"), "THINBTA")
})

test_that("treatment codes are escaped in the path", {
  httr2::local_mocked_responses(function(req) {
    expect_equal(req$url, "http://svc.example/treatments/..%2Fversion")
    httr2::response(body = charToRaw("KCP"))
  })
  expect_equal(MicroFvsClient$new("http://svc.example")$treatment("../version"), "KCP")
})

test_that("run sends one stand, its trees, and only the arguments given", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    # Parse back the JSON httr2 sends for this body.
    json <- do.call(jsonlite::toJSON, c(list(req$body$data), req$body$params))
    sent <<- jsonlite::fromJSON(json, simplifyVector = FALSE)
    httr2::response_json(body = list(
      name = "run", fvs_variant = "PN", stand_id = "1", return_code = 0L,
      fvs_data = list(fvs_summary2 = list(list(year = 2020, tpa = 100)), fvs_compute = list())
    ))
  })
  stand <- data.frame(stand_id = "1", variant = "PN", inv_year = 2020)
  trees <- data.frame(stand_id = "1", species = c("DF", "WH"), diameter = c(10, NA))

  result <- MicroFvsClient$new("http://svc.example")$run(stand, trees, treatments = "06-03")

  expect_equal(sent$stand_init, list(stand_id = "1", variant = "PN", inv_year = 2020))
  expect_equal(sent$tree_init$trees[[2]], list(stand_id = "1", species = "WH"))
  expect_equal(sent$treatments, list("06-03"))
  expect_null(sent$template)
  expect_s3_class(result, "microfvs_result")
  expect_equal(result$fvs_data$fvs_summary2, data.frame(year = 2020L, tpa = 100L))
  expect_s3_class(result$fvs_data$fvs_compute, "data.frame")
})

test_that("run takes exactly one stand", {
  stands <- data.frame(stand_id = c("1", "2"))
  expect_error(MicroFvsClient$new("http://svc.example")$run(stands), "exactly one row")
})

test_that("validation errors list every problem", {
  httr2::local_mocked_responses(function(req) {
    httr2::response_json(422L, body = list(detail = list(
      list(loc = list("body", "stand_init", "inv_year"), msg = "Field required", input = list(stand_id = "1")),
      list(loc = list("body", "tree_init", "trees", 0L, "diameter"), msg = "Input should be greater than 0", input = -1L)
    )))
  })
  client <- MicroFvsClient$new("http://svc.example")

  err <- expect_error(client$run(list(stand_id = "1")), class = "microfvs_validation_error")
  expect_match(conditionMessage(err), "stand_init$inv_year: Field required\n", fixed = TRUE)
  expect_match(conditionMessage(err), "tree_init row 1, diameter: Input should be greater than 0 (got -1)", fixed = TRUE)
  expect_length(err$detail, 2)
})

test_that("missing template variables raise a template error", {
  httr2::local_mocked_responses(function(req) {
    httr2::response_json(422L, body = list(
      detail = "Template rendering failed", template_variables = list("foo"),
      provided_variables = list(), missing_required = list("foo"), missing_optional = list()
    ))
  })
  client <- MicroFvsClient$new("http://svc.example")

  err <- expect_error(client$keyfile("PN", 1, template = "{{ foo }}"), class = "microfvs_template_error")
  expect_equal(err$missing_required, "foo")
})

test_that("other HTTP errors name the request and add a hint for 403", {
  httr2::local_mocked_responses(function(req) httr2::response(403L, body = charToRaw("Forbidden")))
  client <- MicroFvsClient$new("http://svc.example")

  err <- expect_error(client$healthcheck(), class = "microfvs_http_error")
  expect_match(conditionMessage(err), "403 error for GET http://svc.example/healthcheck. Check the x-api-key")
  expect_match(conditionMessage(err), ": Forbidden$")
})
