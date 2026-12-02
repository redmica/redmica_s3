# S3 plugin for Redmine/RedMica

[![Tests master](https://github.com/redmica/redmica_s3/actions/workflows/tests-master.yml/badge.svg?branch=master)](https://github.com/redmica/redmica_s3/actions/workflows/tests-master.yml)

## Description
This [Redmine](http://www.redmine.org) plugin makes file attachments be stored on [Amazon S3](http://aws.amazon.com/s3) rather than on the local filesystem.

## Supported Versions

| Version | RedMica | Redmine |
| ------- | ------- | ------- |
| v5.0.0 or later | v4.2 or later | trunk |
| v4.0.0 | v4.1 | v7.0 |
| v3.2.0 | v4.0 | v6.1 |

## Installation

> [!Note]
> The `master` branch is a development branch and may include incompatible changes. Use a version tag for installation and updates.

1. Make sure Redmine is installed and cd into it's root directory
2. Clone the latest release or a specific version tag:
   ```
   git clone -b <version-tag> https://github.com/redmica/redmica_s3.git plugins/redmica_s3
   ```
3. `cp plugins/redmica_s3/config/s3.yml.example config/s3.yml`
4. Edit config/s3.yml with your favourite editor
5. `bundle install --without development test` for installing this plugin dependencies (if you already did it, doing a `bundle install` again would do no harm)
6. Restart web server/upload to production/whatever
7. *Optional*: Run `rake redmica_s3:files_to_s3` to upload files in your files folder to s3

## Options Detail
* access_key_id: string key (optional; see [AWS Credentials](#aws-credentials))
* secret_access_key: string key (optional; see [AWS Credentials](#aws-credentials))
* session_token: string session token for temporary credentials (optional; used only with access_key_id and secret_access_key)
* bucket: string bucket name (required)
* folder: string folder name inside bucket (for example: 'attachments')
* endpoint: string endpoint instead of s3.amazonaws.com
* region: string aws region (activate when endpoint is not set)
* thumb_folder: string folder where attachment thumbnails are stored; defaults to 'tmp'
* import_folder: string folder where import files are stored temporarily; defaults to 'tmp'

## AWS Credentials

If both `access_key_id` and `secret_access_key` are set, the plugin uses them as static credentials.

If both are left empty, the plugin passes no credentials to the AWS SDK, which resolves them through its [default credential provider chain](https://docs.aws.amazon.com/sdk-for-ruby/v3/developer-guide/credential-providers.html). This lets you use an IAM role instead of long-lived access keys, for example:

* an EC2 instance profile
* an ECS task role
* IAM Roles for Service Accounts (IRSA) on EKS
* `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` environment variables or a shared credentials file

```yaml
production:
  access_key_id:
  secret_access_key:
  bucket: my-redmine-bucket
  folder: attachments
  region: ap-northeast-1
```

Setting only one of the two keys is a configuration error.

The IAM role or user needs at least the following permissions on the bucket:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::my-redmine-bucket"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::my-redmine-bucket/*"
    }
  ]
}
```

## Forked From
* https://github.com/tigrish/redmine_s3
* https://github.com/ka8725/redmine_s3

## Development with Docker

### Prerequisites

* Docker

### Launching Redmine

```
cd docker/
docker compose up -d app
docker compose exec app bin/rails s
```

If you want to run Redmine in production mode, you can use the following command:

```
docker compose exec app bin/rails s -e production
```

Visit http://localhost:3000 to access Redmine.

> [!Note]
> In the Docker development environment, [floci](https://github.com/floci-io/floci) is used as the S3 emulator.
> S3 files are stored under `/app/data/s3/.accounts/000000000000/<bucket>/` in the `s3` container.

### Running Tests

```
cd docker/
docker compose up -d --wait
docker compose exec app bin/rails redmine:plugins:test NAME=redmica_s3
```

> [!Note]
> You also need to have the selenium service running to exexute tests.

## Releasing

The `master` branch is used for development, and the `stable` branch is used for releases.

1. Bump the version in `init.rb`
2. Ensure all tests pass on `master`
3. Merge `master` into `stable`
4. Ensure all tests pass on `stable`
5. Create a tag on `stable`, then create a release from that tag

## License
This plugin is released under the [MIT License](http://www.opensource.org/licenses/MIT).
