# XNAT DICOM Downloader

Small command-line tool for downloading MRI DICOMs from XNAT and organizing them into a shared folder layout.

It supports:

- Download by XNAT experiment/session label.
- Download by DICOM patient name, such as `NC138_24M`.
- Batch download from a text file of DICOM patient names.
- Local metadata cache so slow patient-name lookup is only done once per project.
- Organized output like:

```text
organized_output/
└── NC138_24M/
    └── 20260701/
        └── 1.localizer/
            └── NC138_24M.20260701.104307.1.localizer.Echo_1.00001.dcm
```

## Install

Clone or download this repository, then run:

```bash
cd xnat-dicom-downloader
./install.sh
source ./env.sh
```

Check that the commands are available:

```bash
xnat-dicom-download --help
xnat-dicom-batch --help
```

### Requirements

- macOS or Linux
- Python 3.10 or newer
- XNAT username/password
- Network/VPN access to your XNAT server

The installer creates a local `.venv/` and installs:

- `xnat`
- `pydicom`

If macOS only has Python 3.9, install a newer Python first:

```bash
brew install python@3.12
./install.sh
```

## Single Subject Download

Recommended usage is by DICOM patient name:

```bash
xnat-dicom-download \
  --xnat-bin .venv/bin/xnat \
  --host https://xnat-research.urmc-sh.rochester.edu \
  --user YOUR_USERNAME \
  --project 7267 \
  --dicom-patient-name NC138_24M \
  --output ./downloads/NC138_24M \
  --organized-output /Volumes/SchifittoLab/xnat-s3/7267
```

The command will ask for your XNAT password if needed.

Outputs:

```text
./downloads/NC138_24M/xnat_raw/      original XNAT download
./downloads/NC138_24M/incoming/      flat DICOM staging folder
/Volumes/SchifittoLab/xnat-s3/7267/  shared organized DICOM output
```

## Batch Download

Create a patient list:

```text
NC138_24M
NC135_BSL
```

Then run:

```bash
xnat-dicom-batch \
  --host https://xnat-research.urmc-sh.rochester.edu \
  --user YOUR_USERNAME \
  --project 7267 \
  --patient-list examples/patients.txt \
  --work-dir ./downloads \
  --organized-output /Volumes/SchifittoLab/xnat-s3/7267
```

## Metadata Cache

Looking up a DICOM patient name can be slow the first time because the tool may need to inspect every experiment in a project.

The tool saves a cache here by default:

```text
./.cache/xnat_patient_cache_PROJECT.json
```

For shared batch use, put the cache in the shared project folder:

```bash
--metadata-cache /Volumes/SchifittoLab/xnat-s3/7267/.xnat_patient_cache_7267.json
```

After the first full lookup, later subjects should resolve quickly. If the XNAT server gets new data, the tool checks for experiments missing from the cache and fetches only those.

To force a full rebuild:

```bash
--refresh-cache
```

## Rebuild Outputs Without Re-downloading

If a download completed but organizing failed, reuse the existing `xnat_raw/` folder:

```bash
xnat-dicom-download \
  --xnat-bin .venv/bin/xnat \
  --host https://xnat-research.urmc-sh.rochester.edu \
  --user YOUR_USERNAME \
  --project 7267 \
  --dicom-patient-name NC138_24M \
  --output ./downloads/NC138_24M \
  --organized-output /Volumes/SchifittoLab/xnat-s3/7267 \
  --skip-download
```

The staging filenames are short hash-based names to avoid macOS/Linux filename length limits. The final organized filenames still use DICOM headers and follow the readable study layout.

## Download By Known XNAT Experiment

If you already know the XNAT session label:

```bash
xnat-dicom-download \
  --xnat-bin .venv/bin/xnat \
  --host https://xnat-research.urmc-sh.rochester.edu \
  --user YOUR_USERNAME \
  --project 7267 \
  --subject NC138 \
  --session 26_07_01-10_34_49-DST-1_3_12_2_1107_5_2_43_167029 \
  --direct-experiment \
  --output ./downloads/NC138_24M \
  --organized-output /Volumes/SchifittoLab/xnat-s3/7267
```

## Troubleshooting

### `xnat CLI not found`

Use the venv created by the installer:

```bash
--xnat-bin .venv/bin/xnat
```

### Python version error

`xnat` requires Python 3.10 or newer. On macOS:

```bash
brew install python@3.12
./install.sh
```

### Patient name lookup is slow

This is expected only on the first run for a project. Reuse the same `--metadata-cache` file for future downloads.

### Duplicate output files

If the same organized filename already exists, the tool writes a `-v1`, `-v2`, etc. copy instead of overwriting.

## Command Reference

```bash
xnat-dicom-download --help
xnat-dicom-batch --help
```
