import gleam/erlang/process
import gleam/io
import mist
import parser
import router.{Context}

// Import your new Context type
import simplifile
import wisp
import wisp/wisp_mist

pub fn main() {
  wisp.configure_logger()
  let file_path = "./reasons.json"

  // Bind the outcome of the file reading and parsing to a top-level variable
  let reasons_data = case simplifile.read(from: file_path) {
    Ok(raw_json) -> {
      case parser.data_decoder(raw_json) {
        Ok(reasons) -> {
          io.println("Successfully decoded reasons!")
          reasons
          // This gets returned and bound to 'reasons_data'
        }
        Error(_json_error) -> {
          io.print_error("❌ Failed to parse JSON")
          panic as "Handle JSON parsing failure"
        }
      }
    }
    Error(file_error) -> {
      let err_msg = simplifile.describe_error(file_error)
      io.print_error("❌ Could not read file: " <> err_msg)
      panic as "Handle file read failure"
    }
  }

  // Initialize your application context with the loaded data
  let ctx = Context(reasons: reasons_data)
  let secret_key_base = wisp.random_string(64)

  // Use a closure to inject the context into your router
  let assert Ok(_) =
    wisp_mist.handler(
      fn(req) { router.handle_request(req, ctx) },
      secret_key_base,
    )
    |> mist.new
    |> mist.port(8000)
    |> mist.start

  process.sleep_forever()
}
