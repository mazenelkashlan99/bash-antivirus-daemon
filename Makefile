.PHONY: prebuild daemon restore

daemon: prebuild
	./antivirusd.sh testdir malicious_dir 5

prebuild:
	mkdir -p malicious_dir  # create it without error if it already exists

restore: prebuild
	./restore.sh testdir malicious_dir