"""Render each page of a PDF as a separate PNG image."""

import argparse
from pathlib import Path
import sys

try:
    import pymupdf
except ImportError:
    print("PyMuPDF is required. Install dependencies with: uv pip install -r requirements.txt", file=sys.stderr)
    sys.exit(1)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Convert every page in a PDF to a separate PNG file."
    )
    parser.add_argument("pdf", type=Path, help="source PDF file")
    parser.add_argument(
        "-o",
        "--output-dir",
        type=Path,
        help="directory for PNG files (default: <pdf name>_png next to the PDF)",
    )
    parser.add_argument(
        "--dpi", type=int, default=150, help="rendering resolution (default: 150)"
    )
    args = parser.parse_args()
    if args.dpi <= 0:
        parser.error("--dpi must be greater than zero")
    return args


def main() -> None:
    args = parse_args()
    pdf_path = args.pdf.resolve()
    if not pdf_path.is_file():
        print(f"PDF not found: {args.pdf}", file=sys.stderr)
        sys.exit(1)

    output_dir = args.output_dir or pdf_path.with_name(f"{pdf_path.stem}_png")
    output_dir.mkdir(parents=True, exist_ok=True)
    zoom = args.dpi / 72
    matrix = pymupdf.Matrix(zoom, zoom)

    with pymupdf.open(pdf_path) as document:
        page_count = len(document)
        for page_number, page in enumerate(document, start=1):
            output_path = output_dir / f"page-{page_number:03}.png"
            page.get_pixmap(matrix=matrix, alpha=False).save(output_path)
            print(output_path)

    print(f"Converted {page_count} page(s) to {output_dir}")


if __name__ == "__main__":
    main()
