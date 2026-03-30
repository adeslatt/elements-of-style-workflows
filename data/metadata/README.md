# data/metadata/

This folder holds sample metadata for PRJEB80304.

## How to populate this folder

Run this command to download the ENA filereport for the study:

```bash
wget -O PRJEB80304_samples.tsv \
  'https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJEB80304&result=read_run&fields=run_accession,sample_accession,experiment_accession,library_strategy,library_source,instrument_model,sample_title,sample_description,fastq_bytes&format=tsv'
```

The file is NOT committed to this repository because it may contain
information subject to data access policies. Always download it fresh
from ENA and verify the sample counts match what is described in the book.

## Expected contents after download

| Column | Description |
|--------|-------------|
| run_accession | ERR... accession for each sequencing run |
| sample_accession | ERS... accession for each biological sample |
| library_strategy | RNA-Seq or similar |
| instrument_model | e.g. Illumina NovaSeq 6000 |
| sample_title | human-readable sample name |
| fastq_bytes | file size — useful for estimating download time |

## Data access note

PRJEB80304 is an open-access dataset deposited in the ENA.
No account or credentials are required to download the data.
