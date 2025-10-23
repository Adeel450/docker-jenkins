pipeline {

	agent any
	environment {
		DOCKER_HUB_CREDENTIALS  = credentials('docker-hub-credentials')
		IMAGE_NAME = 'your-dockerhub-username/docker-jenkins-demo'
		IMAGE_TAG = "${BUILD_NUMBER}"

	}


	stages {
	    stage('Checkout') {
		steps {
		    checkout scm
		}
	    }

	    stage('Build Application') {
		steps {
		    script {
			 echo 'Building Node.js application...'
  			 sh 'npm install'
		    }
		}
	     }

	    stage('Unit Tests') {
                steps {
                    script {
                         echo 'Running unit tests in Docker container...'
                         sh 'docker-compose -f docker-compose.test.yml run --rm unit-tests'


	     stage('Static Code Analysis') {
		steps {
		    script {
			echo 'Running SonarQube analysis...'
			withSonarQubeEnv('sonarqube') {
				sh '''
				    sonar-scanner \
				    -Dsonar.projectKey=docker-jenkins-demo \
				    -Dsonar.sources=. \
				    -Dsonar.host.url=http://54.242.254.135:9000 \
				    -Dsonar.login=${SONAR_TOKEN}
				'''
				}
		  	   }
			}
		  }

	    stage('Quality gate')
		steps {
		    script {
			 echo 'Waiting for Qualtiy Gate...'
			 timeout(time: 5, unit: 'MINUTES') {
				waitForQaulitygate abortPipeline: true
			 }
		    }
		}
	     }

	    stage('Run Tests')
		steps {
		    script {
			echo 'Running applicaiton tests..."
			sh 'npm test'


	     stage('Build Docker Image')
		   steps {
			script {
			      echo 'Building Docker imae...'
			      def image = docker.build("${IMAGE_NAME}:${IMAGE_TAG}")
			      docker.build("${IMAGE_NAME}:latest")

			}
		    }
              }

	      stage("Security Scan") {
			steps {
			    script {
				echo 'Scanning Docker image for vulnerabilities...'
				sh "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:latest image ${IMAGE_NAME}:${IMAGE_TAG}"
	      }

	   }
	}

	     stage('Integration Tests') {
                steps {
                    script {
                         echo 'Runnig Integration tests...'
                         sh 'docker-compose -f docker-compose.test.yml up -d app-test'
			 sh 'sleep 30' 
			 sh 'docker-compose -f docker-compose.test.yml run --rm integration-tests'
			}
		}
		post {
		   always {
			sh 'docker-compose -f docker-compose.test.yml down || true'
                }
	   }

	}

	     stage('Smoke Tests') {
                steps {
                    script {
                         echo 'Running  sme tests on deployedd application..'
                         sh '''
				sleep 20
				curl -f http://localhost/health
				curl -f http://localhost/ | grep "hello from Docker"

				# Test response time
				response_timeout=$(curl -o /dev/null -s -w '%{time_total}' http://localhos/)
				echo "Smoke tests passed!"
			    '''

			   }
			}

		}

		



	      stage('Push to Docker Hub') {
			steps {
			   script {
				echo 'Pushing image to Doker Hub..."
				docker.withRegistry('https://registry.hub.docker.com', 'docker-hub-credentials') {
					def image = docker.image("${IMAGE_NAME}:${IMAGE_TAG}")
					image.push()
					image.push('latest')
				}
			   }
			}
	    }

	    stage('Deploy to Staging') {
			steps {
			    script {
				  echo 'Deploying to staging enivronment...'
				  sh './deploy.sh'
 				}
  			}
		}

	    stage('Integration tests') {
		  steps {
		      script {
			  echo 'Running Integration test...'
			  sh '''
			      # Wait for application to be ready
			      sleep 10
			      curl -f http://localhost/health
			      curl -f http://localhost/ | grep "Hello from Docker"

			      echo "Integration tests passed!"
			    '''
 			   }
			}
		  }
				
				

	    stage('Clean Up')
		  steps {
		      script {
			  echo 'Cleanup local image..'
 			  sh "docker rmi ${IMAGE_NAME}:${IMAGE_TAG} || true"
		          sh "docker rmi ${IMAGE_NAME}:latest || true"
		      }
		  } 
             }
         }

	 post {
	     always {
		 echo 'Pipeline completed'
 		 archiveArtifacts artifacts: 'performance_results.txt', allowEmptyArchive: true

	     }

	     success {
		  echo 'Pipeline succedded'
		  echo 'Application deployed and tested successfully;
		  emailtext (
			 subject:  "SUCCESS: Job '${env.JOB_NAME} [${env.BUILD_NUMBER}]'",
			 body: "Good new! The pipeline succeded. Application is deployed and running.",
			 to: "${env.CHANGE>AUTHOR_EMAIL}"
		  )
		
	     }
	     failure {
		 echo 'Pipeline failed!'

		 sh 'docker-compose logs || true'
		 emailtext (
			subjetc: "FAILED: job '${env.JOB_NAME} [${env.BUILD_NUMBER}]'",
			body: "Bad new! The pipeline failed. Please check the logs.",
			to: "${env.CHANGE_AUTHOR_EMAIL}"
	     }
         }
}
				
