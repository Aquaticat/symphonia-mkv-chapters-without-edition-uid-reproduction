// Probe each named Matroska file with Symphonia and print one line for it.
//
// The exit status is nonzero when any file is refused.

use std::env;
use std::fs::File;
use std::path::Path;
use std::process::ExitCode;

use symphonia::core::formats::probe::Hint;
use symphonia::core::formats::FormatOptions;
use symphonia::core::io::MediaSourceStream;
use symphonia::core::meta::MetadataOptions;

fn main() -> ExitCode {
    let paths: Vec<String> = env::args().skip(1).collect();
    if paths.is_empty() {
        println!("usage: repro <file>...");
        return ExitCode::from(2);
    }

    let mut refused = false;
    for path in paths {
        let file = match File::open(&path) {
            Ok(file) => file,
            Err(error) => {
                println!("{path}: open failed: {error}");
                refused = true;
                continue;
            }
        };
        let stream = MediaSourceStream::new(Box::new(file), Default::default());
        let mut hint = Hint::new();
        if let Some(extension) = Path::new(&path)
            .extension()
            .and_then(|value| value.to_str())
        {
            hint.with_extension(extension);
        }
        match symphonia::default::get_probe().probe(
            &hint,
            stream,
            FormatOptions::default(),
            MetadataOptions::default(),
        ) {
            Ok(format) => println!("{path}: OK tracks={}", format.tracks().len()),
            Err(error) => {
                println!("{path}: {error:?}");
                refused = true;
            }
        }
    }

    if refused {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}
