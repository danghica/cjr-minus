#include "cJSON.h"
#include "lodepng.h"

#include <fstream>
#include <iostream>
#include <iterator>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

static std::vector<float> affine(const cJSON *model, const std::string &name,
                                 const std::vector<float> &x, bool relu) {
    const auto *matrix = cJSON_GetObjectItemCaseSensitive(model, (name + ".weight").c_str());
    const auto *bias = cJSON_GetObjectItemCaseSensitive(model, (name + ".bias").c_str());
    if (!cJSON_IsArray(matrix) || !cJSON_IsArray(bias) ||
        cJSON_GetArraySize(matrix) != cJSON_GetArraySize(bias))
        throw std::runtime_error("Invalid layer dimensions");
    std::vector<float> output;
    const cJSON *row = matrix->child;
    for (const cJSON *b = bias->child; b; b = b->next, row = row->next) {
        if (!cJSON_IsArray(row) || static_cast<size_t>(cJSON_GetArraySize(row)) != x.size() ||
            !cJSON_IsNumber(b))
            throw std::runtime_error("Invalid weight row");
        const cJSON *value = row->child;
        float sum = 0.0f;
        for (float feature : x) {
            if (!cJSON_IsNumber(value)) throw std::runtime_error("Invalid weight");
            sum += static_cast<float>(value->valuedouble) * feature;
            value = value->next;
        }
        sum += static_cast<float>(b->valuedouble);
        output.push_back(relu && sum < 0.0f ? 0.0f : sum);
    }
    return output;
}

int main(int argc, char **argv) {
    if (argc != 3) {
        std::cerr << "Usage: cli_tool weights.json image.png\n";
        return 2;
    }
    try {
        std::ifstream weights(argv[1], std::ios::binary);
        if (!weights) throw std::runtime_error("Cannot open weights");
        std::string json((std::istreambuf_iterator<char>(weights)), std::istreambuf_iterator<char>());
        std::unique_ptr<cJSON, decltype(&cJSON_Delete)> model(cJSON_Parse(json.c_str()), cJSON_Delete);
        if (!model) throw std::runtime_error("Invalid model JSON");
        std::vector<unsigned char> rgba;
        unsigned width = 0, height = 0;
        auto err = lodepng::decode(rgba, width, height, argv[2]);
        if (err || width != 28 || height != 28) throw std::runtime_error("Expected a 28-by-28 PNG");
        std::vector<float> x;
        x.reserve(width * height);
        for (size_t i = 0; i < rgba.size(); i += 4)
            x.push_back(static_cast<float>(rgba[i]) / 255.0f);
        x = affine(model.get(), "input_layer", x, true);
        x = affine(model.get(), "hidden_layer", x, true);
        x = affine(model.get(), "output_layer", x, false);
        if (x.size() != 10) throw std::runtime_error("Expected ten output classes");
        size_t best = 0;
        for (size_t i = 1; i < x.size(); ++i)
            if (x[i] > x[best]) best = i;
        std::cout << best << '\n';
    } catch (const std::exception &err) {
        std::cerr << err.what() << '\n';
        return 1;
    }
}
