; extends

([
  (call_expression
    function: (field_expression
      value: (identifier) @variable.receiver))
  (generic_function
    function: (field_expression
      value: (identifier) @variable.receiver))
]
  (#set! priority 130))
