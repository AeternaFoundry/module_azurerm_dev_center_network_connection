variable "dev_center_network_connections" {
  description = <<EOT
Map of dev_center_network_connections, attributes below
Required:
    - domain_join_type
    - location
    - name
    - resource_group_name
    - subnet_id
Optional:
    - domain_name
    - domain_password
    - domain_password_key_vault_id (with domain_password_key_vault_secret_name, reads domain_password from Key Vault instead)
    - domain_password_key_vault_secret_name (with domain_password_key_vault_id, reads domain_password from Key Vault instead)
    - domain_username
    - organization_unit
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    domain_join_type                      = string
    location                              = string
    name                                  = string
    resource_group_name                   = string
    subnet_id                             = string
    domain_name                           = optional(string)
    domain_password                       = optional(string)
    domain_password_key_vault_id          = optional(string)
    domain_password_key_vault_secret_name = optional(string)
    domain_username                       = optional(string)
    organization_unit                     = optional(string)
    tags                                  = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        (v.domain_password_key_vault_id == null) == (v.domain_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both domain_password_key_vault_id and domain_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9-_.]{2,62}$", v.name))
      )
    ])
    error_message = "must start with an alphanumeric character, may contain alphanumeric characters, dashes, underscores or periods and must be between 3 and 63 characters long"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        contains(["AzureADJoin", "HybridAzureADJoin", "None"], v.domain_join_type)
      )
    ])
    error_message = "must be one of: \"AzureADJoin\", \"HybridAzureADJoin\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        v.domain_name == null || (can(regex("^[a-zA-Z0-9-]([a-zA-Z0-9-.]{0,253}[a-zA-Z0-9-])?$", v.domain_name)))
      )
    ])
    error_message = "must start or end with an alphanumeric character or dashes, may contain alphanumeric characters, dashes or periods and must be between 1 and 255 characters long"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        v.domain_password == null || (length(v.domain_password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        v.domain_username == null || (can(regex("^\\w+([-+.']\\w+)*@\\w+([-.]\\w+)*\\.\\w+([-.]\\w+)*$", v.domain_username)))
      )
    ])
    error_message = "is not a valid email"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        v.organization_unit == null || (length(v.organization_unit) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dev_center_network_connections : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

