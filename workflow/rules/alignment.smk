rule query_name_sort:
    input:
        bamfile=bamfile,
    output:
        bam=temp(wrkdir / "alignments" / "{sample}.qsorted.bam"),
    conda:
        "../envs/samtools.yaml"
    threads: 8
    params:
        mem_thread=8000,
    resources:
        mem_mb=9 * 8000,
        runtime=24 * 60,
        nodes=1,
        tmpdir=scratch_dir,
    log:
        logdir / "samtools/{sample}_sort.log",
    message:
        "Sorting and indexing recalibrated bam file"
    shell:
        " ( "
        " samtools sort -n --threads 8 -m{params.mem_thread}m -T {resources.tmpdir} -o {output.bam} {input.bamfile} "
        " )"


rule bwa_map:
    """
    First pass alignemnt
    Aligning reads to the genome using BWA
    """
    input:
        genome=genome,
        fastq_r1=temp(
            wrkdir / "fastq" / "{run_id}" / "cutadapt" / "{sample}_R1_trim.fastq.gz"
        ),
        fastq_r2=temp(
            wrkdir / "fastq" / "{run_id}" / "cutadapt" / "{sample}_R2_trim.fastq.gz"
        ),
    output:
        temp(wrkdir / "alignments" / "{sample}_aln.bam"),
    params:
        library_prep_kit=library_prep_kit,
        pid=config["pid"],
        sample=config["sample"],
        extra_preprocess="",
    threads: 24
    resources:
        mem_mb=24000,
        runtime=72 * 60,
        nodes=1,
        tmpdir=scratch_dir,
    conda:
        "../envs/bwa.yaml"
    message:
        "First pass alignemnt. Aligning reads to the genome using BWA."
    log:
        logdir / "bwa" / "first_pass_align_{sample}.log",
    shell:
        "("
        'bwa mem -Y -K 150000000 -t {threads} -p {input.genome} -R "@RG\\tID:A\\tLB:{params.library_prep_kit}\\tSM:{params.pid}_{params.sample}\\tPL:ILLUMINA" - '
        "| samtools view -b - > {output}"
        ")"
