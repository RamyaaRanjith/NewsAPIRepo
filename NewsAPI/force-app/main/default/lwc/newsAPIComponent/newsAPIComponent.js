import { LightningElement, track } from 'lwc';
import retriveNewsBykeyword from "@salesforce/apex/newsAPIController.retriveNewsByKeyword";

export default class NewsComponent extends LightningElement {
    @track selectedNews = {};
    keyword = '';
    newsByKeywordFiltered = [];
    isReadyToShow = true;
    showModal = false;

    handleKeywordChange(event) {
        this.keyword = event.target.value;
    }

    handleSearch() {
        if (this.keyword) {
            this.loadNewsByKeyword();
        }
    }

    handleKeyPress(event) {
        if (event.key === 'Enter') {
            this.handleSearch();
        }
    }

    handleShowModal(event) {
        let idToShow = event.target.dataset.item.toString();
        this.selectedNews = this.newsByKeywordFiltered.filter((element) => element.id === idToShow)[0];
        this.showModal = true;
    }

    closeModal() {
        this.showModal = false;
    }

    loadNewsByKeyword() {
        this.isReadyToShow = false;
        retriveNewsBykeyword({ keyword: this.keyword })
            .then((result) => {
                if (result && result.articles) {
                    this.newsByKeywordFiltered = result.articles.map((item, index) => {
                        let id = `new_${index + 1}`;
                        let date = new Date(item.publishedAt).toDateString();
                        let name = item.source.name;
                        return { ...item, id: id, name: name, date: date };
                    });
                }
            })
            .catch((error) => {
                console.error('Error fetching news', error);
            })
            .finally(() => {
                this.isReadyToShow = true;
            });
    }
}
