export DEBIAN_FRONTEND=noninteractive
export OPENBLAS_NUM_THREADS=2
apt-get update
apt-get install -y --no-install-recommends g++ make libboost-system-dev libboost-thread-dev \
    libboost-filesystem-dev libprotobuf-dev protobuf-compiler libgoogle-glog-dev \
    libgflags-dev liblmdb-dev libhdf5-dev libopenblas-dev ca-certificates
git -c http.version=HTTP/1.1 clone --depth 1 --branch 1.0 https://github.com/BVLC/caffe.git /app/caffe
cd /app/caffe
test "$(git rev-parse HEAD)" = eeebdab16155d34ff8f5f42137da7df4d1c7eab0

# Protobuf 3.21 dropped the separate warning threshold.
sed -i -E 's/SetTotalBytesLimit\(([^,]*),[^)]*\)/SetTotalBytesLimit(\1)/' src/caffe/util/io.cpp
# The bundled CIFAR records are raw pixels, so the mean tool needs only LMDB.
sed -i '/^#ifdef USE_OPENCV$/d; /^#else$/,+2d; /  if (DecodeDatumNative/,+2c\  CHECK(!datum.encoded());
/    DecodeDatumNative(\&datum);/c\    CHECK(!datum.encoded());' tools/compute_image_mean.cpp
arch=$(g++ -print-multiarch)
cat > Makefile.config <<EOF
BUILD_DIR := build
CPU_ONLY := 1
USE_OPENCV := 0
USE_LEVELDB := 0
USE_LMDB := 1
BLAS := open
BLAS_INCLUDE := /usr/include/$arch/openblas-pthread
BLAS_LIB := /usr/lib/$arch/openblas-pthread
INCLUDE_DIRS := /usr/include/hdf5/serial
LIBRARY_DIRS := /usr/lib/$arch/hdf5/serial
CUSTOM_CXX := g++
EOF
make proto
make -j4 all
download=$(mktemp -d)
trap 'rm -rf "$download"' EXIT
archive="$download/cifar.tar.gz"
url=https://cave.cs.toronto.edu/kriz/cifar-10-binary.tar.gz
args=()
size=170052171
chunk=15000000
for ((start=0; start<size; start+=chunk)); do
    end=$((start+chunk-1))
    if ((end>=size)); then end=$((size-1)); fi
    printf -v part '%012d' "$start"
    if ((start)); then args+=(--next); fi
    args+=(-fsSL --retry 2 --max-time 180 --range "$start-$end"
           --output "$download/$part.part" "$url?range=$start")
done
curl --parallel --parallel-max 12 "${args[@]}"
cat "$download"/*.part > "$archive"
printf '%s  %s\n' c32a1d4ab5d03f1284b67883e8d87530 "$archive" | md5sum -c
tar -xzf "$archive" --strip-components=1 -C data/cifar10 cifar-10-batches-bin
examples/cifar10/create_cifar10.sh
