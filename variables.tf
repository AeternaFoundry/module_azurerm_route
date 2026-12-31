variable "routes" {
  description = <<EOT
Map of routes, attributes below
Required:
    - address_prefix
    - name
    - next_hop_type
    - resource_group_name
    - route_table_name
Optional:
    - next_hop_in_ip_address
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    address_prefix         = string
    name                   = string
    next_hop_type          = string
    resource_group_name    = string
    route_table_name       = string
    next_hop_in_ip_address = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,78}[a-zA-Z0-9_]?$", v.name))
      )
    ])
    error_message = "should be between 1 and 80 characters, start with an alphanumeric, end with an alphanumeric or underscore and can contain alphanumerics, underscores, periods, and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,78}[a-zA-Z0-9_]?$", v.route_table_name))
      )
    ])
    error_message = "should be between 1 and 80 characters, start with an alphanumeric, end with an alphanumeric or underscore and can contain alphanumerics, underscores, periods, and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        length(v.address_prefix) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        contains(["Internet", "None", "VirtualAppliance", "VirtualApplianceEcmp", "VirtualNetworkGateway", "VnetLocal"], v.next_hop_type)
      )
    ])
    error_message = "must be one of: \"Internet\", \"None\", \"VirtualAppliance\", \"VirtualApplianceEcmp\", \"VirtualNetworkGateway\", \"VnetLocal\""
  }
  validation {
    condition = alltrue([
      for k, v in var.routes : (
        v.next_hop_in_ip_address == null || (length(v.next_hop_in_ip_address) > 0)
      )
    ])
    error_message = "must not be empty"
  }
}

