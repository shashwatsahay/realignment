
rule duplicates:
    input:
        bam=wrkdir / "alignments" / "{sample}.sorted.bam",
        bai=wrkdir / "alignments" / "{sample}.sorted.bam.bai",
    output:
        bam=temp(wrkdir / "alignments" / "{sample}.dedup.cram"),
    conda:
        "../envs/sambamba.yaml"
    threads: 8
    log:
        logdir / "gatk/{sample}_dedup.log",
    resources:
        mem_mb=8000,
        runtime=72 * 60,
        nodes=1,
        tmpdir=scratch_dir,
    message:
        "Marking duplicates"
    shell:
        " ( "
        " sambamba markdup -t {threads} --tmpdir {resources.tmpdir} {input.bam} {output.bam}"
        " )"
