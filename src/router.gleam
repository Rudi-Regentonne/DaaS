import gleam/int
import gleam/json
import gleam/string
import parser.{
  type DowntimeData, downtime_data_encoder, get_fully_random_reason,
  get_random_reason, get_reason_by_index, selected_excuse_encoder,
}
import wisp.{type Request, type Response}

pub type Context {
  Context(reasons: DowntimeData)
}

pub fn handle_request(req: Request, ctx: Context) -> Response {
  use <- wisp.log_request(req)

  case wisp.path_segments(req) {
    ["api", "reasons"] -> {
      let json_string =
        downtime_data_encoder(ctx.reasons)
        |> json.to_string()

      wisp.response(500)
      |> wisp.json_body(json_string)
    }
    ["api", "random"] -> {
      case get_fully_random_reason(ctx.reasons) {
        Ok(selected_excuse) -> {
          let json_string =
            selected_excuse_encoder(selected_excuse)
            |> json.to_string()

          wisp.response(500)
          |> wisp.json_body(json_string)
        }
        Error(Nil) -> {
          wisp.not_found()
          |> wisp.string_body("Internal Server Error")
        }
      }
    }
    ["api", "random", category_key] -> {
      case get_random_reason(ctx.reasons, category_key) {
        Ok(selected_excuse) -> {
          let json_string =
            selected_excuse_encoder(selected_excuse)
            |> json.to_string()

          wisp.response(500)
          |> wisp.json_body(json_string)
        }
        Error(Nil) -> {
          wisp.not_found()
          |> wisp.string_body("category not found")
        }
      }
    }
    ["api", "reasons", category_key, number_str] -> {
      case int.parse(number_str) {
        Ok(index) -> {
          case get_reason_by_index(ctx.reasons, category_key, index) {
            Ok(selected_excuse) -> {
              let json_string =
                selected_excuse_encoder(selected_excuse)
                |> json.to_string()

              wisp.response(500)
              |> wisp.json_body(json_string)
            }
            Error(Nil) -> {
              wisp.not_found()
              |> wisp.string_body("Reason index or category not found")
            }
          }
        }
        Error(Nil) -> {
          wisp.response(400)
          |> wisp.string_body(
            "The final URL segment must be a valid integer ID",
          )
        }
      }
    }

    path -> {
      let missing_path = string.join(path, with: "/")

      wisp.not_found()
      |> wisp.string_body("Path not found: /" <> missing_path)
    }
  }
}
