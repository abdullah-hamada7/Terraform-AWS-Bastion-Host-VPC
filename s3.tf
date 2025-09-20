resource "aws_s3_bucket" "app_data" {
  bucket = var.s3_bucket_name

  tags = {
    Name = "Application-Data-Bucket"
  }
}

# Block all public access to the bucket
resource "aws_s3_bucket_public_access_block" "app_data" {
  bucket = aws_s3_bucket.app_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}