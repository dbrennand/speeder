FROM golang:alpine@sha256:d2a2953d97dbb8118f3cb2bb1e6984f85449b4439aca1be3a0882f2df21af8c3 as build
# Set working directory
WORKDIR /
# Required to clone the librespeed/speedtest-cli repo and install GCC to build the CLI
RUN apk add --no-cache git build-base
# Clone the librespeed/speedtest-cli repo
# renovate: datasource=github-releases depName=librespeed/speedtest-cli
RUN git clone --branch v1.0.15 https://github.com/librespeed/speedtest-cli.git
WORKDIR /speedtest-cli
# Build the librespeed CLI binary
RUN go build -o librespeed main.go

FROM ghcr.io/astral-sh/uv:python3.13-alpine@sha256:d345e98c59fd42fe68130a5672fb6ecbc05aa81ef9ba64ba26297e4fed9b0360
COPY pyproject.toml /
COPY uv.lock /
COPY speeder.py /
WORKDIR /
RUN uv sync --no-dev
# Copy the librespeed CLI binary to the Python image to reduce size
COPY --from=build /speedtest-cli/librespeed .
# Run speedtest script
CMD ["uv", "run", "--no-dev", "speeder.py"]
