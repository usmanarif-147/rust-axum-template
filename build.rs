use std::path::PathBuf;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Generate descriptor for gRPC reflection
    let out_dir = PathBuf::from(std::env::var("OUT_DIR")?);
    let descriptor_path = out_dir.join("descriptor.bin");

    tonic_build::configure()
        .file_descriptor_set_path(&descriptor_path)
        .compile(
            &["grpc/health_service.proto"],
            &["grpc"],
        )?;

    // Ensure descriptor file is included at build time
    println!("cargo:rerun-if-changed=grpc/health_service.proto");

    Ok(())
}