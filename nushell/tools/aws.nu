export-env {
  let env_dir = ($env.HOME | path join '.aws/.env')

  let profile_file = ($env_dir | path join 'AWS_PROFILE')
  if ($profile_file | path exists) {
    $env.AWS_PROFILE = (open --raw $profile_file | decode utf-8 | str trim)
  }

  let region_file = ($env_dir | path join 'AWS_REGION')
  if ($region_file | path exists) {
    $env.AWS_REGION = (open --raw $region_file | decode utf-8 | str trim)
  }
}

def aws-store [key: string, value: string] {
  let env_dir = ($env.HOME | path join '.aws/.env')
  if not ($env_dir | path exists) {
    mkdir $env_dir
  }
  $value | save --force ($env_dir | path join $key)
}

export def --env --wrapped aws [...args: string] {
  if ($args | is-empty) {
    ^aws
    return
  }

  match $args.0 {
    profile => {
      let profile_file = ($env.HOME | path join '.aws/.env/AWS_PROFILE')
      if ($args | length) > 1 and $args.1 == 'current' and ($profile_file | path exists) {
        return (open --raw $profile_file | decode utf-8 | str trim)
      }

      let config_file = ($env.HOME | path join '.aws/config')
      if not ($config_file | path exists) {
        error make {msg: $"AWS config not found: ($config_file)"}
      }

      let profiles = (
        open --raw $config_file
        | lines
        | each { |line|
          let section = ($line | str trim)
          if $section == '[default]' {
            'default'
          } else if ($section | str starts-with '[profile ') and ($section | str ends-with ']') {
            $section | str replace '[profile ' '' | str replace ']' '' | str trim
          } else {
            null
          }
        }
        | compact
      )
      if ($profiles | is-empty) {
        error make {msg: $"No AWS profiles found in ($config_file)"}
      }

      let selected = ($profiles | input list --fuzzy 'Select AWS profile')
      if $selected == null {
        return
      }

      $env.AWS_PROFILE = $selected
      aws-store 'AWS_PROFILE' $selected
    }
    region => {
      let region_file = ($env.HOME | path join '.aws/.env/AWS_REGION')
      if ($args | length) > 1 and $args.1 == 'current' and ($region_file | path exists) {
        return (open --raw $region_file | decode utf-8 | str trim)
      }

      let regions = (
        http get 'https://raw.githubusercontent.com/boto/botocore/refs/heads/develop/botocore/data/endpoints.json'
        | get partitions
        | first
        | get regions
        | transpose region description
        | sort-by region
      )
      let selected = ($regions | input list --fuzzy 'Select AWS region')
      if $selected == null {
        return
      }

      $env.AWS_REGION = $selected.region
      aws-store 'AWS_REGION' $selected.region
    }
    _ => {
      ^aws ...$args
    }
  }
}

export def s3-bucket-delete-all-versions [bucket: string] {
  let all_objects = (
    ^aws s3api list-object-versions
      --bucket $bucket
      --output json
      --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}'
    | from json
  )
  if $all_objects.Objects == null {
    error make {msg: 'Bucket has no versions'}
  }

  let delete = ($all_objects | to json --raw)
  ^aws s3api delete-objects --bucket $bucket --delete $delete
}

export def s3-bucket-enable-versioning [bucket: string] {
  ^aws s3api put-bucket-versioning --bucket $bucket --versioning-configuration Status=Enabled
}
