print(
    """
    \tAlignment pipeline for UMI based sequencing reads
    \tAuthor: Shashwat Sahay
    \tEmail: shashwat.sahay@charite.de
    \tVersion: 0.2.0

    """
)


def get_data_time():
    now = datetime.now()

    dt_string = now.strftime("%d/%m/%Y %H:%M:%S")
    return "========= " + dt_string + " ========= "


print(get_data_time(), "Starting run")

#######################################################################
################# Sanity check on the input data ######################
#######################################################################

if "sample" not in config:
    raise ValueError("Sample name not provided")

if "pid" not in config:
    raise ValueError("Patient ID not provided")


##########################################################
###### Setting Sequencing type and related parameters ####
##########################################################

if "SeqType" not in config:
    raise ValueError("Sequencing type not provided")
else:
    seq_type = config["SeqType"]
    if seq_type not in ["WGS", "WES", "Panel"]:
        raise ValueError("Invalid sequencing type provided")
    if seq_type in ["WES", "Panel"]:
        if "target_regions" not in config:
            raise ValueError("Target regions not provided")
        else:
            target_regions = config["target_regions"]

        if "chrom_sizes" not in config:
            raise ValueError("Chromosome sizes not provided")
        else:
            chrom_sizes = config["chrom_sizes"]
        if "dict_genome" not in config:
            raise ValueError("Genome not provided")
        else:
            dict_genome = config["dict_genome"]

        if "bait_regions" not in config:
            print(
                get_data_time(),
                "Bait regions not provided will be calculated from target regions",
            )
        else:
            bait_regions = config["bait_regions"]


##########################################################
################ Setting Library kit #####################
##########################################################

if "library_prep_kit" in config:
    library_prep_kit = config["library_prep_kit"]
    if library_prep_kit == "":
        library_prep_kit = "Unknown"
else:
    library_prep_kit = "Unknown"


##########################################################
################## Setting Genome ########################
##########################################################

if "genome" not in config:
    raise ValueError("Genome not provided")
else:
    genome = config["genome"]

if "dbsnp" not in config:
    raise ValueError("dbSNP file not provided")
else:
    dbsnp = config["dbsnp"]


##########################################################
############# Setting working directory ##################
##########################################################

if "work_dir" not in config:
    raise ValueError("Work directory not provided")
else:
    wrkdir = Path(config["work_dir"])

if "log_dir" not in config:
    logdir = wrkdir / "logs"
else:
    logdir = Path(config["log_dir"])

if "scratch_dir" not in config:
    scratch_dir = tempfile.gettempdir()
else:
    scratch_dir = config[
        "scratch_dir"
    ]  # snakemake doesnt accept path in resources has to be a string
    if not os.path.exists(scratch_dir):
        print(get_data_time(), "Scratch directory does not exist")
        os.makedirs(scratch_dir)

print(get_data_time(), "Setting working directory to %s" % wrkdir)
print(get_data_time(), "Setting log directory to %s" % logdir)
print(get_data_time(), "Setting temp directory to %s" % scratch_dir)


#########################################################################
############# Setting variables related to trimming #####################
#########################################################################

if "trim_adapters" not in config or (not config["trim_adapters"]):
    print(get_data_time(), "Adapter trimming has been turned off")
    config["trim_adapters"] = False
    adapter_seq_r1 = None
    adapter_seq_r2 = None
else:
    if config["trim_adapters"]:
        if "Adapter_R1" not in config:
            raise ValueError("Adapter sequence for R1 not provided")
        else:
            adapter_seq_r1 = config["Adapter_R1"]
        if "Adapter_R3" not in config:
            raise ValueError("Adapter sequence for R3 not provided")
        else:
            adapter_seq_r2 = config["Adapter_R3"]


if "max_coverage" not in config:
    print(get_data_time(), "Setting default value for max_coverage to 10000")
    max_coverage = 10000
else:
    max_coverage = config["max_coverage"]
bamfile = config["bamfile"]
