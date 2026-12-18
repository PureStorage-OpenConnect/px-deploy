I want you to end-to-end test different deployment options

as a summary, create a markdown list in tests/summary.md containing the following colums:
case, status phase 1, status phase 2, status phase 3, status phase 4, start time, duration from start to end of Phase 2

## [Phase 1]
create deployments. Appendix A contains a list with the numbering of the case, cloud, platform and template
you can run multiple tests at the same time, but only two deployments per cloud in parallel

create the deployments using "go run . create -n [name] -t [template] --cloud [cloud] --platform [platform] 
deployment name should be composed in the following format: dpaul-test-[case]

check the output of the initial run for errors. if the initial run was successful, mark [Phase 1] ok and enter [Phase 2]

if you find an error, stop this test and mark [Phase 1] as failed, analyze the error and store your findings in format markdown in tests/[case]-phase1-error.md Do not destroy the deployment, do not start further tests

## [Phase 2]
check the deployment status using "go run . status" every minute. do the first check two minutes after finishing [Phase 1]

if deployments on platforms k8s,eks,aks,gke show status ready within 40 minutes mark [Phase 2] ok and enter [Phase 3]
if deployments on platform ocp4 show status ready within 80 minutes mark [Phase 2] ok and enter [Phase 3]

if deployment does not show status ready within the defined time, connect to the deployment and check logs in /var/log/px-deploy/ on all its master nodes for potential errors. Analyze the reason and store your results in tests/[case]-phase2-error.md
Mark [Phase 2] for this test as failed. Do not destroy the deployment. Do not start further tests

## [Phase 3]
connect to the deployment using "go run . connect" 
run the template specific test cases defined in [Appendix B]
if the tests do not show errors mark [Phase 3] ok and enter [Phase 4]
if there are errors mark [Phase 3] as failed, stop the test, do not destroy the deployment, analyze the reason and store your findings in format markdown in tests/[case]-phase3-error.md

## [Phase 4]
destroy the deployment using "go run . destroy". Analyze the output. if you find an error, mark [Phase 4] as failed, analyze the error and store your findings in format markdown in tests/[case]-phase4-error.md
if there is no error mark [Phase 4] ok. 


### [Appendix A] List of test cases:


| Case	 | Cloud	| Platform	| Template |
| ------ | ------ | -------- | ---------- |
| 1-1 | aws | k8s | px |
| 1-2 | aws | k8s | px-backup |
| 1-3 | aws | k8s | metro |
| 1-4 | aws | eks | px |
| 1-5 | aws | ocp4 | px |
| 1-6 | aws | ocp4 | ocp-kubevirt |
| 2-1 | vsphere| k8s | px |
| 2-2 | azure | k8s | px |
| 2-3 | azure | aks | px |
| 3-1 | gcp | k8s | px |
| 3-2 | gcp | gke | px |


### [Appendix B] Template specific test cases:

#### Template px 
1. check health of pods in namespace portworx
2. check output of pxctl for errors. Ignore errors on telemetry

#### Template px-backup
1. run all tests defined for template px
2. check health of pods in namespace central

#### Template ocp-kubevirt
1. run all tests defined for Template px on master-1 and master-2
2. check health of deployment in namespace pxbbq

#### Template metro
1. run all tests defined for Template px on master-1 and master-2
2. check if both portworx clusterdomains are active
