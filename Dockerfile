FROM rocker/verse

RUN apt-get update && apt-get install -y \
    make \
    && rm -rf /var/lib/apt/lists/*

RUN install2.r --error --skipinstalled \
    arsenal \
    broom \
    car \
    dplyr \
    factoextra \
    ggfortify \
    ggh4x \
    ggplot2 \
    ggeffects \
    gridExtra \
    htmlwidgets \
    knitr \
    maps \
    marginaleffects \
    modelsummary \
    patchwork \
    plotly \
    pROC \
    readr \
    readxl \
    reshape2 \
    rmarkdown \
    scales \
    shiny \
    stringr \
    tibble \
    tidyr \
    tidyverse

    
RUN quarto --version && make --version    

WORKDIR /home/rstudio/work
