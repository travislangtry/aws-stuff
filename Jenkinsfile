pipeline {
  agent {
    kubernetes {
      defaultContainer 'terraform'
      yaml '''
apiVersion: v1
kind: Pod
spec:
  securityContext:
    runAsUser: 1000
    runAsGroup: 1000
    fsGroup: 1000
  initContainers:
    - name: fetch-tools
      image: alpine:3
      securityContext:
        runAsUser: 0
      command: ["sh", "-c"]
      args:
        - |
          set -e
          apk add --no-cache curl unzip
          TF_VERSION=1.16.5
          cd /tmp
          curl -fsSLO https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_linux_amd64.zip
          curl -fsSLO https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_SHA256SUMS
          grep "terraform_${TF_VERSION}_linux_amd64.zip" terraform_${TF_VERSION}_SHA256SUMS | sha256sum -c -
          unzip -o terraform_${TF_VERSION}_linux_amd64.zip terraform -d /tools
          curl -fsSL -o /tools/aws_signing_helper https://rolesanywhere.amazonaws.com/releases/1.8.5/X86_64/Linux/Amzn2023/aws_signing_helper
          echo "beec9ed1c492d93db809890f16713e3556353294b823c2184ad4e891f1b2b54d  /tools/aws_signing_helper" | sha256sum -c -
          chmod 755 /tools/terraform /tools/aws_signing_helper
      volumeMounts:
        - name: tools
          mountPath: /tools
  containers:
    - name: terraform
      image: public.ecr.aws/aws-cli/aws-cli:latest
      command: ["sleep"]
      args: ["infinity"]
      tty: true
      env:
        - name: AWS_CONFIG_FILE
          value: /etc/aws/config
        - name: HOME
          value: /tmp
        - name: TF_IN_AUTOMATION
          value: "1"
        - name: TF_INPUT
          value: "0"
      resources:
        requests:
          cpu: 500m
          memory: 512Mi
        limits:
          memory: 2Gi
      volumeMounts:
        - name: tools
          mountPath: /tools
          readOnly: true
        - name: aws-cert
          secret:
            secretName: jenkins-aws-plan-cert
            defaultMode: 0440
        - name: aws-config
          configMap:
            name: aws-config-plan
  volumes:
    - name: tools
      emptyDir: {}
    - name: aws-cert
      secret:
        secretName: jenkins-aws-cert
        defaultMode: 0440
    - name: aws-config
      configMap:
        name: aws-config
'''
    }
  }

  options {
    disableConcurrentBuilds()
    buildDiscarder(logRotator(numToKeepStr: '20'))
    timeout(time: 30, unit: 'MINUTES')
  }

  stages {
    stage('Identity') {
      steps {
        sh 'aws sts get-caller-identity'
        sh '/tools/terraform version'
      }
    }

    stage('Format') {
      steps {
        sh '/tools/terraform fmt -check -recursive -diff'
      }
    }

    stage('Bootstrap: validate and plan') {
      steps {
        dir('bootstrap') {
          sh '/tools/terraform init'
          sh '/tools/terraform validate'
          sh '/tools/terraform plan -lock=false -no-color -out=tfplan'
          sh '/tools/terraform show -no-color tfplan > plan.txt'
        }
      }
    }

    stage('Platform: validate and plan') {
      steps {
        dir('platform') {
          sh '/tools/terraform init'
          sh '/tools/terraform validate'
          sh '/tools/terraform plan -lock=false -no-color -out=tfplan'
          sh '/tools/terraform show -no-color tfplan > plan.txt'
        }
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: '*/plan.txt', allowEmptyArchive: true
    }
  }
}