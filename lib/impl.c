#include "exports.h"
#include <tree_sitter/api.h>

const TSLanguage *tree_sitter_json(void);

bool exports_moonbit_community_tree_sitter_types_parse_json(
    exports_string_t *source, exports_string_t *ret) {
    TSParser *parser = ts_parser_new();
    TSTree *tree = NULL;
    *ret = (exports_string_t){0};
    if (parser && ts_parser_set_language(parser, tree_sitter_json())) {
        tree = ts_parser_parse_string(parser, NULL, (const char *)source->ptr,
                                      source->len);
    }
    if (tree) {
        TSNode root = ts_tree_root_node(tree);
        if (!ts_node_has_error(root) && ts_node_named_child_count(root) == 1) {
            // Transfer the allocated string to wit-bindgen's post-return hook.
            char *sexp = ts_node_string(root);
            if (sexp) exports_string_set(ret, sexp);
        }
        ts_tree_delete(tree);
    }
    if (parser) ts_parser_delete(parser);
    exports_string_free(source);
    return ret->ptr != NULL;
}
