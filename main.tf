# Create instances in the public subnet
resource "aws_instance" "public" {
  count                       = 1
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = "my-key-pair"
  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.main.id]
  tags = merge(
    var.tags,
    {
      Name = "Public Instance ${count.index + 1}",
      Environment = "staging"
    }
  )
  associate_public_ip_address = true

  # Automatic SSH key setup and software installation
  # Connection configuration for provisioner
  connection {
    type        = "ssh"
    user        = "ubuntu"
    # Prefer an absolute path here; ~ is not expanded by Terraform's file() function
    private_key = file("/home/gus/.ssh/my-key-pair.pem")
    host        = self.public_ip
  }

  # Copy SSH key to remote server
  provisioner "file" {
    # Use absolute path for local source file - Terraform does not expand ~
    source      = "/home/gus/.ssh/yes.pub"
    destination = "/home/ubuntu/.ssh/yes.pub"
  }

  # Install and configure software
  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "cat ~/.ssh/yes.pub >> ~/.ssh/authorized_keys",
      "rm ~/.ssh/yes.pub",
      "sudo apt-get install -y nginx",
    ]
  }
}
