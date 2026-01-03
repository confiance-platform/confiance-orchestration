api-gateway build failed like this 

ore-1.12.1.jar (882 kB at 752 kB/s)
[INFO] ------------------------------------------------------------------------
[INFO] BUILD FAILURE
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  01:56 min
[INFO] Finished at: 2026-01-03T05:37:30Z
[INFO] ------------------------------------------------------------------------
Error:  Failed to execute goal on project api-gateway: Could not resolve dependencies for project com.confiance:api-gateway:jar:1.0.0
Error:  dependency: com.confiance:common-lib:jar:1.0.0 (compile)
Error:  	Could not find artifact com.confiance:common-lib:jar:1.0.0 in github-parent (https://maven.pkg.github.com/confiance-platform/confiance-parent)
Error:  	Could not find artifact com.confiance:common-lib:jar:1.0.0 in github-common (https://maven.pkg.github.com/confiance-platform/confiance-common-lib)
Error:  	Could not find artifact com.confiance:common-lib:jar:1.0.0 in central (https://repo.maven.apache.org/maven2)
Error:  
Error:  -> [Help 1]
Error:  
Error:  To see the full stack trace of the errors, re-run Maven with the -e switch.
Error:  Re-run Maven using the -X switch to enable full debug logging.
Error:  
Error:  For more information about the errors and possible solutions, please read the following articles:
Error:  [Help 1] http://cwiki.apache.org/confluence/display/MAVEN/DependencyResolutionException
Error: Process completed with exit code 1.





common-lib build failed like this 

/usr/bin/docker buildx build --cache-from type=gha --cache-to type=gha,mode=max --iidfile /home/runner/work/_temp/docker-actions-toolkit-a39eKg/build-iidfile-e0fec2613f.txt --label org.opencontainers.image.created=2026-01-03T05:39:30.895Z --label org.opencontainers.image.description= --label org.opencontainers.image.licenses= --label org.opencontainers.image.revision=3b3eb4e37a264d035f1c4ff5a35807a131fd4b84 --label org.opencontainers.image.source=https://github.com/confiance-platform/confiance-common-lib --label org.opencontainers.image.title=confiance-common-lib --label org.opencontainers.image.url=https://github.com/confiance-platform/confiance-common-lib --label org.opencontainers.image.version=latest --attest type=provenance,mode=max,builder-id=https://github.com/confiance-platform/confiance-common-lib/actions/runs/20672901704 --tag ***/confiance-common-lib:latest --tag ***/confiance-common-lib:main-3b3eb4e --metadata-file /home/runner/work/_temp/docker-actions-toolkit-a39eKg/build-metadata-ba8d3646c3.json --push .
#0 building with "builder-0f9b9cf9-43cb-4ed5-9ea6-4acbcd87bba8" instance using docker-container driver

#1 [internal] load build definition from Dockerfile
#1 transferring dockerfile: 2B done
#1 DONE 0.0s
ERROR: failed to build: failed to solve: failed to read dockerfile: open Dockerfile: no such file or directory
Error: buildx failed with: ERROR: failed to build: failed to solve: failed to read dockerfile: open Dockerfile: no such file or directory


