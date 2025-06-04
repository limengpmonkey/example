import os
from minio import Minio
import sys
import traceback


BUCKET = os.environ.get('SIMU_BUCKET')
if BUCKET is None:
    BUCKET = "hotwheels-simulation-prod"
GIFT_URL_PRE = 'https://ads-mirror.tos-cn-beijing-selfdrive.ivolces.com/'

class MinioClient(object):
    def __init__(self, bucket_name=None):
        if bucket_name is not None:
            self.bucket_name = bucket_name
        else:
            self.bucket_name = BUCKET
        self.minio = Minio('tos-s3-cn-beijing-selfdrive.ivolces.com',
                           access_key='AKLTMjY5YTRmODYwOTM3NGQ5ZmJlZGYyOTgwOGI4Nzc1MTc',
                           secret_key='WkdNd1pqVXhZVE5tWW1FMk5EQTROamd6TlRBeFl6TXhaREJqTXpWaE1qRQ==',
                           region='cn-beijing-selfdrive',
                           secure=True)
        self.minio.enable_virtual_style_endpoint()

    def put_object(self, localFile, filename):
        try:
            with open(localFile, 'rb') as file_data:
                file_stat = os.stat(localFile)
                self.minio.put_object(self.bucket_name, filename, file_data, file_stat.st_size)
            return self.get_url_by_name(filename)
        except Exception as e:
            print("putObject exception:  msg={}".format(traceback.format_exc()))
            raise e

    def get_url_by_name(self, filename):
        return GIFT_URL_PRE + filename

def main():
    if len(sys.argv) != 3:
        print("Usage: python script_name.py <local_file_path> <file_name_on_minio>")
        sys.exit(1)

    local_file_path = sys.argv[1]
    file_name_on_minio = sys.argv[2]
    minio_client = MinioClient(bucket_name="ads-mirror")
    url = minio_client.put_object(local_file_path, file_name_on_minio)
    print(f"File uploaded successfully. URL: {url}")

if __name__ == "__main__":
    main()
