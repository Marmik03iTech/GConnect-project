import { LightningElement, api, track } from 'lwc';
import { deleteRecord } from 'lightning/uiRecordApi';
import HEADER_ICONS  from '@salesforce/resourceUrl/Header_Icons';
import MC_Site_URL from '@salesforce/label/c.MC_Site_URL';
import updateDocumentType from '@salesforce/apex/AccountMainContractorController.updateDocumentType';

export default class GconnectFileUpload extends LightningElement {

    MC_Site_URL = MC_Site_URL;

    @api recordId;
    @api uploadSectionName;
    @api showPreview;
    @api sectionTitle;
    @api updateType = null;
    @api targetName = null;


    @track fileUploadIcon = `${HEADER_ICONS}/HeaderIcons/FileUpload.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;
    @track uploadedFiles = [];
    @track isImage = true;
    @track filePreviewUrl;
    @track isPreviewEnabled = false;
    @track allowDeleteRecord = false;
    
    @track showFileUploadError = false;
    @track isFileUploded = false;

    connectedCallback(){
        console.log('recordId File Upload --> ', this.recordId);
        const style = document.createElement('style');
        style.innerText = `
                
                .dialogueHeader {
                    border-bottom-style: none !important;
                    border-top-left-radius: 15px !important;
                    border-top-right-radius: 15px !important;
                }

                .dialogueFooter {
                    border-top-style: none !important;
                    border-bottom-left-radius: 15px !important;
                    border-bottom-right-radius: 15px !important;
                }

                .file-upload-modal .slds-modal__container{
                    max-width: 28rem !important; 
                } 
                   

        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);
        
    }

    handleUploadClick(event){
        
        if(this.isFileUploded == true){
            if(this.uploadSectionName == 'Toxicology Check' || this.uploadSectionName == 'Background Check' || 
                this.uploadSectionName == 'Right To Work Check' ){
                if( this.uploadSectionName == 'Right To Work Check'){
                    this.updateType = 'upload';
                    this.targetName = 'RTWValidate';
                }
                this.dispatchEvent(new CustomEvent('callcontractorupdate', { updateType: 'upload'  }));
            }
            this.showFileUploadError = false;
            this.allowDeleteRecord = false;
            closeModal(event);
        }else{
            this.showFileUploadError = true;
            return;
        }

        
    }

    @api
    getUpdateType(){
        return {
            updateType:this.updateType,
            targetName:this.targetName
        };
    }

    handleUploadFinished(event){
        this.uploadedFiles = event.detail.files;
        
        this.uplodedCVId = this.uploadedFiles[0].contentVersionId;
        if (this.uploadedFiles.length > 0){
            this.showFileUploadError = false;
            if(this.showPreview){
                let documentId = this.uploadedFiles[0].documentId;
                this.filePreviewUrl = this.MC_Site_URL + 'sfc/servlet.shepherd/version/download/' +this.uplodedCVId;
                this.isPreviewEnabled = true;
            }

            if(this.uploadSectionName != null){
                updateDocumentType({ contentVersionId: this.uplodedCVId, docType: this.uploadSectionName })
                .then((result) => {
                    this.isFileUploded = true;
                    let fileType = result;
                    if(fileType == 'JPG' || fileType == 'JPEG' || fileType == 'PNG'){
                        this.isImage = true;
                    }else{
                        this.isImage = false;
                    }
                    console.log('Succesfully Updated');
                })
                .catch(error => {
                    console.error('Error in updating field:', error);
                });
            }
        }
    }

    closeModal(event) {
        this.allowDeleteRecord = event.target.dataset.allowDelete;

        if(this.allowDeleteRecord == true){
            this.deleteFile();
        }
        const eventCloseModal = new CustomEvent('callclosemethod');
        this.dispatchEvent(eventCloseModal);
    }

    deleteFile(){
        if (this.uplodedCVId) {
            deleteRecord(this.uplodedCVId)
            .then(() => {
                this.recordId = null; 
                
            })
            .catch(error => {
                console.log('Error deleting record: ' , error);
            });
            this.allowDeleteRecord = false;
        }
    }

}