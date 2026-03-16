# GeneContext-Miner

## 🧬 Protocol Logic
This workflow is designed to extract and analyze the genetic environment (flanking regions) of target genes from bacterial WGS data. 

### **Step-by-Step Workflow:**
1. **Input**: Assembled contigs (Fasta) and a target gene sequence.
2. **Localization**: Use `blastn` to identify the exact coordinates of the target gene within the contigs.
3. **Dynamic Extraction**: 
   - Identify the orientation (Forward/Reverse).
   - Calculate flanking boundaries (e.g., ±10 kb).
   - Handle edge cases (if the target is near the end of a contig).
4. **Extraction**: Use `seqkit` for high-performance sub-sequence retrieval.
5. **Annotation**: Automated annotation of extracted fragments using `Prokka`.
6. **Typing**: Comparative analysis of genetic elements (IS, integrons, etc.) to define "Types".

## 🛠️ Prerequisites
- BLAST+ (`conda install -c bioconda blast`)
- SeqKit (`conda install -c bioconda seqkit`)
- Prokka (`conda install -c bioconda prokka`)