"""
This script support yaml file checking.

author: Feng Xuhua 
Data: 2025-11-20
version: 1.0 initial version
"""
import yaml
import sys

def get_revision(yaml_file, target_name):
    #read yaml file
    with open(yaml_file, "r", encoding="utf-8") as f:
        data = yaml.safe_load(f)

    # checking
    for project in data.get("manifest", {}).get("projects", []):
        if project.get("name") == target_name:
            return project.get("revision")

    return None

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("usage: python script.py <yamlfile_path_name> <check_name>")
        sys.exit(1)

    yaml_file = sys.argv[1]
    target_name = sys.argv[2]

    revision = get_revision(yaml_file, target_name)
    if revision:
        # print(f"{target_name} revision is : {revision}")
        print(f"{revision}")
    else:
        #print(f"no name={target_name}")
        print(f"{revision}")

