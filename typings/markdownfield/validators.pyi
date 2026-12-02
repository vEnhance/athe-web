MARKDOWN_TAGS: set[str]
MARKDOWN_ATTRS: dict[str, set[str]]

class Validator:
    allowed_tags: set[str]
    allowed_attrs: dict[str, set[str]]
    def __init__(
        self,
        allowed_tags: set[str],
        allowed_attrs: dict[str, set[str]],
        filter_style_properties: set[str] | None = ...,
        generic_attribute_prefixes: set[str] | None = ...,
        url_schemes: set[str] = ...,
        sanitize: bool = ...,
        name: str = ...,
        toolbar: list[str] = ...,
    ) -> None: ...

VALIDATORS: dict[str, Validator]
VALIDATOR_STANDARD: Validator
VALIDATOR_CLASSY: Validator
VALIDATOR_NULL: Validator
