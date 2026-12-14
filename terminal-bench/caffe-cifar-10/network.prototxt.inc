name: "CIFAR10 short CPU training"
layer {
  name: "train" type: "Data" top: "data" top: "label"
  include { phase: TRAIN }
  transform_param {
    mean_file: "examples/cifar10/mean.binaryproto"
    scale: 0.0078125
    mirror: true
  }
  data_param { backend: LMDB source: "examples/cifar10/cifar10_train_lmdb" batch_size: 100 }
}
layer {
  name: "test" type: "Data" top: "data" top: "label"
  include { phase: TEST }
  transform_param {
    mean_file: "examples/cifar10/mean.binaryproto"
    scale: 0.0078125
  }
  data_param { backend: LMDB source: "examples/cifar10/cifar10_test_lmdb" batch_size: 100 }
}
layer {
  name: "conv1" type: "Convolution" bottom: "data" top: "conv1"
  convolution_param { num_output: 32 kernel_size: 3 pad: 1 bias_term: false weight_filler { type: "msra" } }
}
layer {
  name: "bn1" type: "BatchNorm" bottom: "conv1" top: "conv1"
  batch_norm_param { moving_average_fraction: 0.9 }
}
layer { name: "scale1" type: "Scale" bottom: "conv1" top: "conv1" scale_param { bias_term: true } }
layer { name: "relu1" type: "ReLU" bottom: "conv1" top: "conv1" }
layer {
  name: "pool1" type: "Pooling" bottom: "conv1" top: "pool1"
  pooling_param { pool: MAX kernel_size: 2 stride: 2 }
}
layer {
  name: "conv2" type: "Convolution" bottom: "pool1" top: "conv2"
  convolution_param { num_output: 64 kernel_size: 3 pad: 1 bias_term: false weight_filler { type: "msra" } }
}
layer {
  name: "bn2" type: "BatchNorm" bottom: "conv2" top: "conv2"
  batch_norm_param { moving_average_fraction: 0.9 }
}
layer { name: "scale2" type: "Scale" bottom: "conv2" top: "conv2" scale_param { bias_term: true } }
layer { name: "relu2" type: "ReLU" bottom: "conv2" top: "conv2" }
layer {
  name: "pool2" type: "Pooling" bottom: "conv2" top: "pool2"
  pooling_param { pool: MAX kernel_size: 2 stride: 2 }
}
layer {
  name: "conv3" type: "Convolution" bottom: "pool2" top: "conv3"
  convolution_param { num_output: 112 kernel_size: 3 pad: 1 bias_term: false weight_filler { type: "msra" } }
}
layer {
  name: "bn3" type: "BatchNorm" bottom: "conv3" top: "conv3"
  batch_norm_param { moving_average_fraction: 0.9 }
}
layer { name: "scale3" type: "Scale" bottom: "conv3" top: "conv3" scale_param { bias_term: true } }
layer { name: "relu3" type: "ReLU" bottom: "conv3" top: "conv3" }
layer {
  name: "pool3" type: "Pooling" bottom: "conv3" top: "pool3"
  pooling_param { pool: AVE kernel_size: 2 stride: 2 }
}
layer {
  name: "dropout" type: "Dropout" bottom: "pool3" top: "pool3"
  dropout_param { dropout_ratio: 0.15 }
}
layer {
  name: "logits" type: "InnerProduct" bottom: "pool3" top: "logits"
  inner_product_param { num_output: 10 weight_filler { type: "xavier" } bias_filler { type: "constant" } }
}
layer { name: "accuracy" type: "Accuracy" bottom: "logits" bottom: "label" top: "accuracy" include { phase: TEST } }
layer { name: "loss" type: "SoftmaxWithLoss" bottom: "logits" bottom: "label" top: "loss" }
