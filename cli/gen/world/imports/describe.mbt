///|
/// Describe one JSON document using the provider selected at composition time.
pub fn describe(source : String) -> String {
  match @types.parse_json(source) {
    Some(tree) => tree
    None => "parse failed"
  }
}
