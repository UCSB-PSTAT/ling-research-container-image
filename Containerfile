FROM registry.cloud.college.ucsb.edu/ucsb/rstudio-base:latest

LABEL maintainer="LSIT Systems <lsitops@ucsb.edu>"

USER root

RUN apt update && \
    apt install -y \
        git \
        wget \
        tcsh \
        gawk \
        tar \
        make && \
    apt-get clean

#-- Install SRILM
RUN mkdir /usr/bin/srilm
WORKDIR /usr/bin/srilm
COPY me_patch.diff .
RUN wget -q https://sjtodd.github.io/ling110/srilm-1.7.3.tar.gz && \
    tar xvf srilm-1.7.3.tar.gz && \
    # Fix SRILM path in top-level Makefile
    sed -i '1i SRILM = /usr/bin/srilm' Makefile && \
    # Inject -std=gnu89 into all Makefiles to ensure C compatibility on GCC 14+
    find . -name "Makefile*" -exec sed -i 's/CFLAGS +=/CFLAGS += -std=gnu89 /g' {} + && \
    # Apply template instantiation fix. Use -p0 because the diff paths are relative to the root.
    patch -p0 < me_patch.diff && \
    rm me_patch.diff && \
    make MAKE_PIC=yes World && \
    make cleanest

RUN mamba install -y -c conda-forge -c bioconda \
    gensim \
    keras \
    morfessor \
    nltk \
    ptable \
    pytest \
    pytorch \
    r-bayestestr \
    r-ca \
    r-cowplot \
    r-devtools \
    r-dirichletreg \
    r-doparallel \
    r-ellipse \
    r-ggalluvial \
    r-ggally \
    r-ggbreak \
    r-ggfittext \
    r-ggforce \
    r-ggplot2 \
    r-ggrepel \
    r-ggthemes \
    r-ggvenndiagram \
    r-ggwordcloud \
    r-keras \
    r-mclust \
    r-ordinal \
    r-plotly \
    r-pvclust \
    r-reticulate \
    r-rjson \
    r-see \
    r-spacyr \
    r-sunburstr \
    scikit-learn \
    spacy \
    textgrid \
    tgt \
    torchaudio \
    torchvision \
    && mamba clean -afy
    
# Because some packages are special:
RUN pip install arpa matplotlib pandas tensorflow-cpu

RUN Rscript -e "install.packages(c('askpass', 'CCA', 'factoextra', 'FactoMineR', 'ggpattern', 'glossr', 'lmerTest', 'vowels'), repos = 'https://cloud.r-project.org/', Ncpus = parallel::detectCores())" &&\
    Rscript -e "pak::pak(c('haleyjeppson/ggmosaic', 'rezonators/rezonateR'))"

USER $NB_USER

# Set environment variables for SRILM
ENV LC_NUMERIC=C \
    PATH=$PATH:/usr/bin/srilm/bin:/usr/bin/srilm/bin/i686-m64
WORKDIR /home/jovyan
