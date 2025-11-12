import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

import getEvidenceCount from '@salesforce/apex/IncidentController.getEvidenceCount';

export default class GConnectEvidenceUpload extends LightningElement {

    @api existingEvidence;
    @api recordId;
    @api sectionName;

    @track evidenceUploadIcon = `${HEADER_ICONS}/HeaderIcons/EvidenceUpload.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;

    @track evidenceFiles = [];
    @track selectedEvidenceFiles = [];

    MAX_FILE_SIZE = 5 * 1024 * 1024; 
    PDF_MAX_FILE_SIZE = 4 * 1024 * 1024; 
    RESIZE_FILE_SIZE = 3 * 1024 * 1024;
    MAX_FILE_COUNT = 5;  

    @track fileCounter = 0; 

    connectedCallback(){
        if(this.existingEvidence != null){
            this.evidenceFiles = [... this.existingEvidence];
        }
        
        
        if(this.recordId != undefined || this.recordId != null || this.recordId != ''){
            this.fetchEvidenceCount();
        }
    }

    fetchEvidenceCount() {
        try {
            const result = getEvidenceCount({ recordId: this.recordId, sectionName: this.sectionName });
            if(result != null){
                this.fileCounter = result; 
            }else{
                this.fileCounter = 0;
            }
        } catch (error) {
            console.error('Error in fetching evidence count:', error);
        }
    }

    handleFileUploadChange(event){
      
       
        const selectedFiles = Array.from(event.target.files); 
        console.log('selectedFiles-->', selectedFiles.length);
        if (selectedFiles.length === 0) return;

        let totalFiles = this.evidenceFiles.length + selectedFiles.length;

        if (totalFiles > this.MAX_FILE_COUNT) {
            this.showErrorToast('You can only upload up to '+ this.MAX_FILE_COUNT +' files.');
            return;
        }
        if(this.evidenceFiles.length > 0){
            this.fileCounter = this.evidenceFiles.length;
        }else{
            this.fileCounter = 0;
        }
        
        
        selectedFiles.forEach(file => {
            
            const fileReader = new FileReader();
            fileReader.onload = () => {

                const base64Data = fileReader.result.split(',')[1];
                const isImage = file.type.startsWith('image/');
                
                if (isImage) {
                    if (file.size <= this.MAX_FILE_SIZE) {
                        if (file.size > this.RESIZE_FILE_SIZE) {
                            this.resizeImage(file, base64Data)
                            .then((resizedBase64) => {
                                this.createEvidenceObject(file, resizedBase64, true);
                            })
                            .catch(() => {
                                this.showErrorToast('Failed to resize the image.');
                            });
                        }else{
                            this.createEvidenceObject(file, base64Data, true);
                        }
                    }else{
                        this.showErrorToast('File size must be under 5 MB size.');
                    }
                }else{
                    if (file.size <= this.PDF_MAX_FILE_SIZE) {
                        this.createEvidenceObject(file, base64Data, false);
                        //this.showErrorToast('Only JPEG, PNG and JPG files are alllowed!');
                    }else{
                        this.showErrorToast('File size must be under 4 MB size.');
                    }
                    
                }
            };
            fileReader.readAsDataURL(file);
            
        });
        console.log('this.evidenceFiles-->', JSON.stringify(this.evidenceFiles));

    }

    createEvidenceObject(file, base64Data, isImage) {
        
        let contentType;
        this.fileCounter++;  
        let fileName;
        if(this.sectionName === 'Incident'){
            fileName = this.sectionName+'_'+this.fileCounter;
        }
        console.log('file-->', JSON.stringify(file));
        if(isImage){
            contentType = file.type.replace('image/', '');
        }else{
            contentType = file.type.replace('application/', '');
        }
        console.log('contentType-->', JSON.stringify(contentType));
        const fileObj = {
            id: Date.now(),
            name: fileName,  
            base64Data: base64Data,
            contentType: file.type,
            isImage: isImage,
            docType: this.sectionName,
            imageSource: 'UPLOAD',
            fileType: contentType,
            preview: isImage ? `data:${file.type};base64,${base64Data}` : null
        };
        console.log('fileObj-->', JSON.stringify(fileObj));
        // Store file objects and ensure the limit is respected
        this.evidenceFiles = [...this.evidenceFiles, fileObj];
    }

    resizeImage(file, base64Data) {
        return new Promise((resolve, reject) => {
            const img = new Image();
            img.src = `data:${file.type};base64,${base64Data}`;
            
            
            img.onload = () => {
                const canvas = document.createElement('canvas');
                const ctx = canvas.getContext('2d');
                const targetSize = this.RESIZE_FILE_SIZE // Target size: 3 MB
                let quality = 0.9; // Start with 90% quality
                let resizedBase64 = '';
                let sizeInBytes = 0;
    
                // Set canvas size based on original image dimensions
                canvas.width = img.width;
                canvas.height = img.height;
    
                // Draw image to canvas
                ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
    
                // Convert PNG to JPG if needed
                let outputFormat = 'image/jpeg';  // Default output as JPG
                if (file.type === 'image/png') {
                    // Draw the image on canvas and convert to JPG
                    resizedBase64 = canvas.toDataURL(outputFormat, quality).split(',')[1];
                } else {
                    // Keep the original type 
                    outputFormat = file.type;
                    resizedBase64 = canvas.toDataURL(outputFormat, quality).split(',')[1];
                }
    
                // Get approximate size in bytes
                sizeInBytes = Math.floor((resizedBase64.length * 3) / 4);
    
                // Use a loop to adjust quality for target size
                while (sizeInBytes > targetSize && quality > 0) {
                    quality -= 0.05; // Reduce quality by 5% per iteration
                    resizedBase64 = canvas.toDataURL(outputFormat, quality).split(',')[1];
                    sizeInBytes = Math.floor((resizedBase64.length * 3) / 4); // Recalculate size
                }
    
                // Check if final size is within limits
                if (sizeInBytes <= targetSize) {
                    resolve(resizedBase64);
                } else {
                    reject(new Error('Unable to compress to desired size'));
                }
            };
    
            img.onerror = (error) => reject(error);
        });
    }

    handleRemoveFile(event){
        const fileId = event.target.dataset.index;
        this.evidenceFiles = this.evidenceFiles.filter(file => file.id !== parseInt(fileId));
    }

    @api
    getEvidenceFiles() {
        return {
            evidenceFiles: this.evidenceFiles
        }
    }

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({title: 'Error',message: message,variant: 'error'}));
    }

}