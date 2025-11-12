import { LightningElement, api, track } from 'lwc';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

export default class GConnectPreviewGallery extends LightningElement {
    @api evidenceList = [];
    @api isEdit =false;

    pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;

    @track showModal = false;
    @track previewLink;
    @track currentIndex = 0;
    @track isImagePreview = false;
    @track isPdfPreview = false;
    @track pdfPreviewUrl='';
    @track previewTitle = '';
    @track fileDownloadIcon = `${HEADER_ICONS}/HeaderIcons/Download.png`;
    @track eyeIcon = `${HEADER_ICONS}/HeaderIcons/eye.png`;

    get totalCount() {
        return this.evidenceList.filter(ev => !ev.isDelete).length;
    }

    get currentIndexDisplay() {
        return this.currentIndex + 1;
    }

    get isFirst() {
        return this.currentIndex === 0;
    }

    get isLast() {
        return this.currentIndex === this.totalCount - 1;
    }

    handlePreviewClick(event) {
        const index = parseInt(event.currentTarget.dataset.index, 10);
        this.currentIndex = index;
        this.loadPreview(index);
    }

    loadPreview(index) {
        const visibleEvidences = this.evidenceList.filter(ev => !ev.isDelete);
        const evidence = visibleEvidences[index];
        if (!evidence) return;

        this.previewLink = evidence.fileLink;
        this.isImagePreview = evidence.isImage;
        this.isPdfPreview = !evidence.isImage;

        if(this.isPdfPreview ) {
            this.pdfPreviewUrl = this.getPreviewUrl(evidence.fileLink, evidence.versionId);
        }       

        this.showModal = true;
    }

    getPreviewUrl(fileUrl, versionId) {
        try {
            if (!fileUrl) return null;

            const baseUrl = fileUrl.split('/sfc/')[0]; 
            const finalVersionId = versionId || this.extractVersionId(fileUrl);

            // return inline preview URL
            return `${baseUrl}/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=${finalVersionId}`;
        } catch (error) {
            console.error('Error generating preview URL:', error);
            return null;
        }
    }

    handleDelete(event) {
        const index = event.currentTarget.dataset.index;
        const id = event.currentTarget.dataset.id;
        this.dispatchEvent(new CustomEvent('deletefile', { detail: { index, id } }));
    }

    extractVersionId(url) {
        const match = url.match(/version\/download\/([a-zA-Z0-9]+)/);
        return match ? match[1] : null;
    }

    handleNext() {
        if (!this.isLast) {
            this.currentIndex += 1;
            this.loadPreview(this.currentIndex);
        }
    }

    handlePrevious() {
        if (!this.isFirst) {
            this.currentIndex -= 1;
            this.loadPreview(this.currentIndex);
        }
    }

    handleDownload(event) {
        const link = event.currentTarget.dataset.link;
        const a = document.createElement('a');
        a.href = link;
        a.target = '_blank';
        a.download = ''; // trigger download if headers allow
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
    }

    closeModal() {
        this.showModal = false;
        this.previewLink = null;
    }
}