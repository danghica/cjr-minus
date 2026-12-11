import torch
from torch import nn

class PositionEncoding(nn.Module):
    def __init__(self, length: int, width: int):
        super().__init__()
        self.register_buffer("pe", torch.empty(1, length, width))

    def forward(self, tensor):
        return tensor + self.pe[:, :tensor.size(1), :]

class RecoveredModel(nn.Module):
    def __init__(self, input_width: int, hidden_width: int, output_width: int,
                 feedforward_width: int, positional_length: int, encoders: int,
                 decoders: int):
        super().__init__()
        self.embedding = nn.Linear(input_width, hidden_width)
        self.pos_encoder = PositionEncoding(positional_length, hidden_width)
        self.transformer_encoder = nn.TransformerEncoder(
            nn.TransformerEncoderLayer(hidden_width, ATTENTION_HEADS, feedforward_width, dropout=0.0),
            encoders, enable_nested_tensor=False
        )
        self.transformer_decoder = nn.TransformerDecoder(
            nn.TransformerDecoderLayer(hidden_width, ATTENTION_HEADS, feedforward_width, dropout=0.0),
            decoders
        )
        self.output_layer = nn.Linear(hidden_width, output_width)

    def features(self, src, tgt):
        src_emb = self.pos_encoder(self.embedding(src))
        tgt_emb = self.pos_encoder(self.embedding(tgt))
        memory = self.transformer_encoder(src_emb)
        return self.transformer_decoder(tgt_emb, memory)

    def forward(self, src, tgt):
        return self.output_layer(self.features(src, tgt))

def main():
    torch.set_num_threads(2)
    original = torch.load("/app/weights.pt", map_location="cpu", weights_only=True)
    length, hidden = original["pos_encoder.pe"].shape[1:]
    layers = lambda part: sum(k.startswith(f"transformer_{part}.layers.")
                              and k.endswith(".linear1.weight") for k in original)
    model = RecoveredModel(
        original["embedding.weight"].shape[1], hidden, original["output_layer.weight"].shape[0],
        original["transformer_encoder.layers.0.linear1.weight"].shape[0], length,
        layers("encoder"), layers("decoder")
    )
    model.load_state_dict(original, strict=True)
    model.eval()
    model.requires_grad_(False)
    data = torch.load("/app/dataset.pt", map_location="cpu", weights_only=True)
    src, tgt = data["src_sequences"], data["tgt_sequences"]
    with torch.no_grad():
        before = torch.nn.functional.mse_loss(model(src, tgt), tgt)
        x = model.features(src, tgt).reshape(-1, hidden).double()
        y = (tgt - model.output_layer.bias).reshape(x.shape[0], -1).double()
        solved = torch.linalg.lstsq(x, y, driver="gelsd").solution
        model.output_layer.weight.copy_(solved.T)
        after = torch.nn.functional.mse_loss(model(src, tgt), tgt)
        if not torch.isfinite(after) or not after < before:
            raise ValueError("The candidate did not improve the original loss")
        for name, value in model.state_dict().items():
            if name != "output_layer.weight" and not torch.equal(value, original[name]):
                raise ValueError(f"Unexpected change to {name}")
    print(f"MSE before: {before.item():.8g}")
    print(f"MSE after: {after.item():.8g}")
    torch.jit.script(model).save("/app/model.pt")

if __name__ == "__main__":
    main()
