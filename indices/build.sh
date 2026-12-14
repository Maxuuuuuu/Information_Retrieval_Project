#!/bin/bash
#SBATCH --account=csedui00041
#SBATCH --partition=csedu
#SBATCH --qos=csedu-normal
#SBATCH --cpus-per-task=4
#SBATCH --mem=31G
#SBATCH --gres=gpu:1
#SBATCH --time=0:30:00
#SBATCH --output=myjob-%j.out
#SBATCH --error=myjob-%j.err

cd /vol/csedu-nobackup/course/I00041_informationretrieval/users/maxgroenendaal2/indices
source .venv/bin/activate
export OPENAI_API_KEY="dummy"
BASE=/vol/csedu-nobackup/course/I00041_informationretrieval/users/maxgroenendaal2
export HF_HOME=$BASE/hf_cache
export HF_DATASETS_CACHE=$HF_HOME/datasets
export HF_HUB_OFFLINE=1
mkdir -p $BASE/cache/triton $BASE/cache/vllm $BASE/cache/xdg $BASE/cache/inductor
export TRITON_CACHE_DIR=$BASE/cache/triton
export PYSERINI_CACHE=$BASE/cache/pyserini
export TMPDIR=$BASE/tmp
export VLLM_CACHE_ROOT=$BASE/cache/vllm
export XDG_CACHE_HOME=$BASE/cache/xdg
export TORCHINDUCTOR_CACHE_DIR=$BASE/cache/inductor
export DRA_VLLM_LOG_DIR=$BASE/total-recall-qa/vllm_logs_${SLURM_JOB_ID}
export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java))))

PYTHONPATH=. 

python parser.py /vol/csedu-nobackup/course/I00041_informationretrieval/shared/trqa/data/shared/corpus_wikipedia_en-20251001_rewritten_partial.jsonl $BASE/indices/parsed

python -m pyserini.index.lucene \
  --collection JsonCollection \
  --input $BASE/indices/parsed \
  --index $BASE/indices/bm25_index \
  --generator DefaultLuceneDocumentGenerator \
  --threads 4 \
  --storePositions \
  --storeDocvectors \
  --storeRaw
