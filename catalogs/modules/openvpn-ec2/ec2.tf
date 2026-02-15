data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "block-device-mapping.volume-type"
    values = ["gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["amazon"]
}

resource "aws_instance" "openvpn" {
  ami                         = data.aws_ami.amazon_linux_2.id
  associate_public_ip_address = true
  instance_type               = var.instance_type
  key_name                    = var.key_pair_name
  subnet_id                   = var.subnet_id

  vpc_security_group_ids = [
    aws_security_group.openvpn.id,
  ]

  root_block_device {
    volume_type           = "gp2"
    volume_size           = var.instance_root_block_device_volume_size
    delete_on_termination = true
  }

  tags = {
    Name        = var.tag_name
    Provisioner = "Terraform"
  }
}

resource "aws_eip" "openvpn_eip" {
  instance = aws_instance.openvpn.id
}

resource "null_resource" "openvpn_bootstrap" {
  provisioner "local-exec" {
    command = <<EOT
aws ssm send-command \
  --document-name "AWS-RunShellScript" \
  --comment "Install OpenVPN" \
  --instance-ids "${aws_instance.openvpn.id}" \
  --region ${var.aws_region} \
  --parameters 'commands=[
    "curl -O ${var.openvpn_install_script_location}",
    "chmod +x openvpn-install.sh",
    "sudo AUTO_INSTALL=y ENDPOINT=${aws_eip.openvpn_eip.public_dns} ./openvpn-install.sh"
  ]'
EOT
  }

  depends_on = [aws_instance.openvpn]
}



resource "null_resource" "openvpn_download_configurations" {
  depends_on = [null_resource.openvpn_update_users_script]

  triggers = {
    ovpn_users = join(" ", var.ovpn_users)
  }

  provisioner "local-exec" {
    command = <<EOT
aws ssm send-command \
  --document-name "AWS-RunShellScript" \
  --instance-ids "${aws_instance.openvpn.id}" \
  --region ${var.aws_region} \
  --output text \
  --query "Command.CommandId" \
  --parameters 'commands=[
    "cd /home/ubuntu",
    "zip ovpn_bundle.zip *.ovpn",
    "base64 ovpn_bundle.zip > ovpn_bundle.b64"
  ]' > cmd_id.txt

COMMAND_ID=$(cat cmd_id.txt)

aws ssm get-command-invocation \
  --command-id "$COMMAND_ID" \
  --instance-id "${aws_instance.openvpn.id}" \
  --region ${var.aws_region} \
  --query "StandardOutputContent" \
  --output text > ovpn_bundle.b64

base64 -d ovpn_bundle.b64 > ${var.ovpn_config_directory}/ovpn_bundle.zip
unzip -o ${var.ovpn_config_directory}/ovpn_bundle.zip -d ${var.ovpn_config_directory}
rm -f cmd_id.txt ovpn_bundle.b64
EOT
  }
}

resource "null_resource" "openvpn_update_users_script" {
  depends_on = [null_resource.openvpn_bootstrap]

  triggers = {
    ovpn_users = join(" ", var.ovpn_users)
  }

  provisioner "local-exec" {
    command = <<EOT
aws ssm send-command \
  --document-name "AWS-RunShellScript" \
  --region ${var.aws_region} \
  --instance-ids "${aws_instance.openvpn.id}" \
  --comment "Provision OpenVPN users" \
  --parameters 'commands=[
"cat <<EOF > /home/ubuntu/update_users.sh",
"#!/bin/bash",
"",
"# Note that this Bash script relies on the the following assumption to work correctly:",
"# For each input into this script as 'CLIENT', the underlying 'openvpn-install.sh' Bash script creates a certificate nameded 'CLIENT.ovpn'.",
"# _Excess client certificates_ are then defined as provsioned client certificates that have no corresponding entry in the input to this script.",
"",
"shopt -s nullglob",
"",
"function is_in_array {",
"  array=$2",
"  for i in ${array[@]}",
"  do",
"    if [[ \\"${i}\\" == \\"$1\\" ]]",
"    then",
"      return 0",
"    fi",
"  done",
"  return 1",
"}",
"",
"if [[ \\"$#\\" -eq \\"0\\" ]]",
"then",
"  script_name=$(basename \\"$0\\")",
"  echo \\"Usage: \${script_name} <username1> ... <usernameN>\\"",
"  echo \\"Example: \${script_name} userOne\\"",
"  echo \\"Example: \${script_name} userOne userTwo\\"",
"  echo \\"\\"",
"  until [[ $REVOKE_ALL_CLIENT_CERTIFICATES =~ ^(Y|n)\$ ]]; do",
"    read -p \\"You've supplied no username. This will REVOKE ALL CLIENT CERTIFICATES! Are you sure? [Y/n]\\" -n 1 -r REVOKE_ALL_CLIENT_CERTIFICATES",
"    echo \\"\\"",
"  done",
"  if [[ $REVOKE_ALL_CLIENT_CERTIFICATES =~ ^[Y]\$ ]]",
"  then",
"    echo \\"Alright. REVOKING ALL CLIENT CERTIFICATES then...\\"",
"  else",
"    echo \\"Aborting.\\"",
"    exit -1",
"  fi",
"fi",
"",
"USERNAMES=\\"$@\\"",
"",
"declare -a ovpn_users",
"for ovpn_filename in *.ovpn",
"do",
"  ovpn_users=(\\"\${ovpn_users[@]}\\" \\"\${ovpn_filename%.*}\\")",
"done",
"",
"for ovpn_user in \${ovpn_users[@]}",
"do",
"  if is_in_array \\"${ovpn_user}\\" \\"${USERNAMES}\\"",
"  then",
"    echo \\"Keeping certificate for user \${ovpn_user}.\\"",
"  else",
"    echo \\"Revoking certificate for user \${ovpn_user}!\\"",
"    export MENU_OPTION=\\"2\\"",
"    export CLIENT=\\"\${ovpn_user}\\"",
"    ./openvpn-install.sh",
"  fi",
"done",
"",
"for username in \${USERNAMES}",
"do",
"  ovpn_filename=\\"${username}.ovpn\\"",
"  if [ -f \\"${ovpn_filename}\\" ]",
"  then",
"      echo \\"File '\${ovpn_filename}' already exists. Skipping.\\"",
"      continue",
"  fi",
"  export MENU_OPTION=\\"1\\"",
"  export CLIENT=\\"${username}\\"",
"  export PASS=\\"1\\"",
"  ./openvpn-install.sh",
"done",
"EOF",
"chmod +x /home/ubuntu/update_users.sh",
"/home/ubuntu/update_users.sh ${join(" ", var.ovpn_users)}"
  ]'
EOT
  }
}
