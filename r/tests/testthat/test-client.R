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
