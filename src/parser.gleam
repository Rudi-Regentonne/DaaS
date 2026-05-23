import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/json
import gleam/list

pub type CategoryObj {
  CategoryObj(category: String, key: String, reasons: List(String))
}

pub type DowntimeData {
  DowntimeData(downtime_categories: Dict(String, CategoryObj))
}

pub type SelectedExcuse {
  SelectedExcuse(category: String, key: String, number: Int, reason: String)
}

@external(erlang, "native_rand", "uniform_int")
pub fn random_int(max: Int) -> Int

fn category_decoder() -> decode.Decoder(CategoryObj) {
  use category <- decode.field("category", decode.string)
  use key <- decode.field("key", decode.string)
  use reasons <- decode.field("reasons", decode.list(decode.string))
  decode.success(CategoryObj(category:, key:, reasons:))
}

pub fn data_decoder(
  json_string: String,
) -> Result(DowntimeData, json.DecodeError) {
  let downtime_decoder = {
    use categories_list <- decode.field(
      "downtime_categories",
      decode.list(category_decoder()),
    )

    let categories_dict =
      categories_list
      |> list.map(fn(c) { #(c.key, c) })
      |> dict.from_list()

    decode.success(DowntimeData(downtime_categories: categories_dict))
  }

  json.parse(from: json_string, using: downtime_decoder)
}

fn category_encoder(category_obj: CategoryObj) -> json.Json {
  json.object([
    #("category", json.string(category_obj.category)),
    #("key", json.string(category_obj.key)),
    #("reasons", json.array(category_obj.reasons, of: json.string)),
  ])
}

pub fn downtime_data_encoder(data: DowntimeData) -> json.Json {
  let categories_list = dict.values(data.downtime_categories)

  json.object([
    #("downtime_categories", json.array(categories_list, of: category_encoder)),
  ])
}

pub fn selected_excuse_encoder(excuse: SelectedExcuse) -> json.Json {
  json.object([
    #("category", json.string(excuse.category)),
    #("key", json.string(excuse.key)),
    #("number", json.int(excuse.number)),
    #("reason", json.string(excuse.reason)),
  ])
}

pub fn get_reason_by_index(
  data: DowntimeData,
  target_key: String,
  index: Int,
) -> Result(SelectedExcuse, Nil) {
  case dict.get(data.downtime_categories, target_key) {
    Ok(category_obj) -> {
      let target_reason =
        category_obj.reasons
        |> list.drop(up_to: index)
        |> list.first

      case target_reason {
        Ok(reason_str) -> {
          Ok(SelectedExcuse(
            category: category_obj.category,
            key: category_obj.key,
            number: index,
            reason: reason_str,
          ))
        }
        Error(Nil) -> Error(Nil)
      }
    }
    Error(Nil) -> Error(Nil)
  }
}

pub fn get_random_reason(
  data: DowntimeData,
  target_key: String,
) -> Result(SelectedExcuse, Nil) {
  case dict.get(data.downtime_categories, target_key) {
    Ok(category_obj) -> {
      let total_reasons = list.length(category_obj.reasons)

      case total_reasons {
        0 -> Error(Nil)
        _ -> {
          let index = random_int(total_reasons)
          get_reason_by_index(data, target_key, index)
        }
      }
    }
    Error(Nil) -> Error(Nil)
  }
}

pub fn get_fully_random_reason(
  data: DowntimeData,
) -> Result(SelectedExcuse, Nil) {
  let categories_list = dict.values(data.downtime_categories)
  let total_categories = list.length(categories_list)

  case total_categories {
    0 -> Error(Nil)
    _ -> {
      let rand_cat_idx = random_int(total_categories)
      let assert Ok(random_category) =
        categories_list
        |> list.drop(up_to: rand_cat_idx)
        |> list.first

      get_random_reason(data, random_category.key)
    }
  }
}
