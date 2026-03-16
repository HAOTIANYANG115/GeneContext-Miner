#!/bin/bash
# ==============================================================================
# Script: extract_context.sh
# Author: Tianyang Hao
# Usage: ./extract_context.sh -i <fasta_dir> -q <target_gene.fa> -l 10000
# ==============================================================================

# 默认参数
FLANK=10000
OUT_DIR="Extracted_Contexts"

while getopts "i:q:l:" opt; do
  case $opt in
    i) IN_DIR=$OPTARG ;;
    q) QUERY=$OPTARG ;;
    l) FLANK=$OPTARG ;;
    *) exit 1 ;;
  esac
done

mkdir -p "$OUT_DIR"
TMP_DB="tmp_db"

echo "🚀 Processing genomes in $IN_DIR..."

for fasta in "$IN_DIR"/*.fasta; do
    name=$(basename "$fasta" .fasta)
    
    # 1. 建立临时 Blast 数据库
    makeblastdb -in "$fasta" -dbtype nucl -out "$TMP_DB" > /dev/null
    
    # 2. 搜索目标基因并获取坐标
    # qseqid sseqid sstart send slen
    res=$(blastn -query "$QUERY" -db "$TMP_DB" -outfmt "6 sseqid sstart send slen" -max_target_seqs 1 | head -n 1)
    
    if [ -z "$res" ]; then
        echo "⚠️  $name: Target gene not found."
        continue
    fi

    sid=$(echo "$res" | cut -f1)
    s1=$(echo "$res" | cut -f2)
    s2=$(echo "$res" | cut -f3)
    total_len=$(echo "$res" | cut -f4)

    # 3. 计算提取区间（处理正反链）
    if [ "$s1" -lt "$s2" ]; then start=$s1; end=$s2; else start=$s2; end=$s1; fi
    
    ext_start=$((start - FLANK))
    ext_end=$((end + FLANK))
    
    # 越界修正
    [ "$ext_start" -lt 1 ] && ext_start=1
    [ "$ext_end" -gt "$total_len" ] && ext_end=$total_len

    # 4. 提取序列并重命名
    seqkit subseq --region "$ext_start-$ext_end" "$fasta" --id-regexp "$sid" \
        -o "$OUT_DIR/${name}_context.fasta" --quiet
    
    echo "✅ $name: Extracted region $ext_start-$ext_end"
done

rm $TMP_DB*
echo "✨ Extraction complete. Results in $OUT_DIR/"