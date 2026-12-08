FROM rocker/verse
RUN 

# Install Quarto Shinylive extension in the project directory
WORKDIR /home/rstudio/work

RUN R -e "install.packages('shinylive', repos='https://cloud.r-project.org')"
