eval_dir=$(mktemp -d)
trap 'rm -rf "$download" "$eval_dir"' EXIT
network=examples/cifar10/cifar10_quick_train_test.prototxt
sed 's/cifar10_test_lmdb/cifar10_train_lmdb/' "$network" > "$eval_dir/train.prototxt"
for split in train test; do
    eval_model="$network"
    if [ "$split" = train ]; then eval_model="$eval_dir/train.prototxt"; fi
    .build_release/tools/caffe.bin test -model "$eval_model" -weights "$snapshot" \
        -iterations "$test_batches" > "$eval_dir/$split.log" 2>&1
done
train=$(awk '/accuracy =/{result=$NF}END{print result}' "$eval_dir/train.log")
test=$(awk '/accuracy =/{result=$NF}END{print result}' "$eval_dir/test.log")
printf 'Train accuracy %s, test accuracy %s\n' "$train" "$test" | tee -a training_output.txt
awk -v train="$train" -v test="$test" 'BEGIN { exit !(train != "" && test > .45 && train <= test + .05) }'
