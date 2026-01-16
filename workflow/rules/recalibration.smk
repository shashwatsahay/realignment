rule baseRecalibrator:
    input:
        bam=wrkdir / "alignments" / "{sample}.dedup.bam",
        dbsnp=dbsnp,
        genome=genome,
    output:
        table=wrkdir / "metrics" / "{sample}.recal_data.table",
        bam=temp(wrkdir / "alignments" / "{sample}.dedup.recall.cram"),
        bai=temp(wrkdir / "alignments" / "{sample}.dedup.recall.crai"),
        analyse_covariates=wrkdir / "metrics" / "{sample}.covariates.pdf",
    conda:
        "../envs/gatk.yaml"
    threads: 8
    resources:
        mem_mb=50000,
        runtime=72 * 60,
        nodes=1,
        tmpdir=scratch_dir,
    log:
        logdir / "gatk/{sample}_recal.log",
    message:
        "Recalibrating with GATK BaseRecalibrator"
    shell:
        " ( "
        " gatk BaseRecalibrator -I {input.bam} -R {input.genome} "
        " --known-sites {input.dbsnp} "
        " -O {output.table} && "
        " gatk ApplyBQSR -I {input.bam} -R {genome} --bqsr-recal-file {output.table} -O {output.bam} && "
        " gatk AnalyzeCovariates "
        " -bqsr {output.table} "
        " -plots {output.analyse_covariates} "
        " ) "
