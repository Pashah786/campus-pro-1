
resource "aws_iam_role" "campus_ec2_role" {
  name = "CampusFlow-EC2-S3-Read"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "campus_s3_read" {
  name = "CampusFlow-S3-Read"
  role = aws_iam_role.campus_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = "arn:aws:s3:::campus-edv-143"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = "arn:aws:s3:::campus-edv-143/*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "campus_profile" {
  name = "CampusFlow-EC2-Profile"
  role = aws_iam_role.campus_ec2_role.name
}
